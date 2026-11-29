<#
.SYNOPSIS
    Detects Segregation of Duties (SoD) conflicts in the ERP access model.

.DESCRIPTION
    Reads the CSV access model in ..\data, expands user -> role -> activity,
    evaluates every rule in sod_rules.csv and applies valid mitigating controls.

    Rule wildcard: activity_b = "ANY" means "any business activity", i.e. any
    activity whose ID does not start with "ADM-".

    Outputs (in ..\output):
      violations.csv       user-level conflicts, Open or Mitigated
      role_conflicts.csv   conflicts built into a single role (role design flaws)
      leaver_findings.csv  terminated users that still hold roles

.PARAMETER AsOf
    Reference date used to decide whether a mitigating control is still valid.
    Defaults to today.

.EXAMPLE
    .\scripts\Get-SoDViolations.ps1

.EXAMPLE
    .\scripts\Get-SoDViolations.ps1 -AsOf 2027-07-01   # simulate expired controls
#>
[CmdletBinding()]
param(
    [string]$DataPath   = (Join-Path $PSScriptRoot '..\data'),
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\output'),
    [datetime]$AsOf     = (Get-Date).Date
)

$ErrorActionPreference = 'Stop'

function Import-ModelFile([string]$Name) {
    Import-Csv -Path (Join-Path $DataPath $Name) -Encoding UTF8
}

$users          = Import-ModelFile 'users.csv'
$userRoles      = Import-ModelFile 'user_roles.csv'
$roleActivities = Import-ModelFile 'role_activities.csv'
$rules          = Import-ModelFile 'sod_rules.csv'
$controls       = Import-ModelFile 'mitigating_controls.csv'

$severityRank = @{ 'Critical' = 1; 'High' = 2; 'Medium' = 3; 'Low' = 4 }

# role_id -> list of activity_id
$roleMap = @{}
foreach ($ra in $roleActivities) {
    if (-not $roleMap.ContainsKey($ra.role_id)) {
        $roleMap[$ra.role_id] = New-Object System.Collections.Generic.List[string]
    }
    $roleMap[$ra.role_id].Add($ra.activity_id)
}

$userIndex = @{}
foreach ($u in $users) { $userIndex[$u.user_id] = $u }

# Returns a hashtable: activity_id -> list of role_ids that grant it
function Get-ActivityGrants([string[]]$RoleIds) {
    $grants = @{}
    foreach ($roleId in $RoleIds) {
        if (-not $roleMap.ContainsKey($roleId)) {
            Write-Warning "Role '$roleId' has no activities in role_activities.csv"
            continue
        }
        foreach ($act in $roleMap[$roleId]) {
            if (-not $grants.ContainsKey($act)) {
                $grants[$act] = New-Object System.Collections.Generic.List[string]
            }
            if (-not $grants[$act].Contains($roleId)) { $grants[$act].Add($roleId) }
        }
    }
    return $grants
}

# Returns the activity pairs (A, B) in $Grants that break $Rule
function Test-SoDRule($Rule, [hashtable]$Grants) {
    $a = $Rule.activity_a
    $b = $Rule.activity_b
    $hits = @()
    if (-not $Grants.ContainsKey($a)) { return $hits }

    if ($b -eq 'ANY') {
        $others = @($Grants.Keys | Where-Object { $_ -ne $a -and $_ -notlike 'ADM-*' } | Sort-Object)
        foreach ($o in $others) { $hits += [pscustomobject]@{ A = $a; B = $o } }
    }
    elseif ($Grants.ContainsKey($b)) {
        $hits += [pscustomobject]@{ A = $a; B = $b }
    }
    return $hits
}

function Find-ValidControl([string]$RuleId, [string]$UserId) {
    $controls | Where-Object {
        $_.rule_id -eq $RuleId -and
        $_.user_id -eq $UserId -and
        [datetime]$_.valid_until -ge $AsOf
    } | Select-Object -First 1
}

# ---------- 1. User-level violations ----------
$violations = New-Object System.Collections.Generic.List[object]

foreach ($group in ($userRoles | Group-Object -Property user_id)) {
    $userId  = $group.Name
    $roleIds = @($group.Group | ForEach-Object { $_.role_id })
    $grants  = Get-ActivityGrants $roleIds
    $user    = $userIndex[$userId]

    foreach ($rule in $rules) {
        foreach ($hit in (Test-SoDRule $rule $grants)) {
            $control   = Find-ValidControl $rule.rule_id $userId
            $status    = 'Open'
            $controlId = ''
            if ($control) { $status = 'Mitigated'; $controlId = $control.control_id }

            $violations.Add([pscustomobject]@{
                user_id      = $userId
                display_name = $user.display_name
                department   = $user.department
                user_status  = $user.status
                rule_id      = $rule.rule_id
                severity     = $rule.severity
                activity_a   = $hit.A
                activity_b   = $hit.B
                roles_a      = ($grants[$hit.A] -join ';')
                roles_b      = ($grants[$hit.B] -join ';')
                risk         = $rule.risk
                status       = $status
                control_id   = $controlId
            })
        }
    }
}

# ---------- 2. Role-level conflicts (conflict inside one role) ----------
$roleConflicts = New-Object System.Collections.Generic.List[object]
foreach ($roleId in ($roleMap.Keys | Sort-Object)) {
    $grants = Get-ActivityGrants @($roleId)
    foreach ($rule in $rules) {
        foreach ($hit in (Test-SoDRule $rule $grants)) {
            $roleConflicts.Add([pscustomobject]@{
                role_id    = $roleId
                rule_id    = $rule.rule_id
                severity   = $rule.severity
                activity_a = $hit.A
                activity_b = $hit.B
                risk       = $rule.risk
            })
        }
    }
}

# ---------- 3. Leavers that still hold access ----------
$leaverFindings = foreach ($ur in $userRoles) {
    $user = $userIndex[$ur.user_id]
    if ($user -and $user.status -eq 'Terminated') {
        [pscustomobject]@{
            user_id          = $ur.user_id
            display_name     = $user.display_name
            termination_date = $user.termination_date
            role_id          = $ur.role_id
            finding          = 'Terminated user still holds an active role'
        }
    }
}

# ---------- Output ----------
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath | Out-Null }

$sortedViolations = $violations |
    Sort-Object @{ Expression = { $severityRank[$_.severity] } }, status, user_id, rule_id

$sortedViolations | Export-Csv -Path (Join-Path $OutputPath 'violations.csv')      -NoTypeInformation -Encoding UTF8
$roleConflicts    | Export-Csv -Path (Join-Path $OutputPath 'role_conflicts.csv')  -NoTypeInformation -Encoding UTF8
@($leaverFindings) | Export-Csv -Path (Join-Path $OutputPath 'leaver_findings.csv') -NoTypeInformation -Encoding UTF8

$open      = @($violations | Where-Object { $_.status -eq 'Open' })
$mitigated = @($violations | Where-Object { $_.status -eq 'Mitigated' })

Write-Host ''
Write-Host "SoD analysis as of $($AsOf.ToString('yyyy-MM-dd'))" -ForegroundColor Cyan
Write-Host "  Violations:        $($violations.Count) (Open: $($open.Count), Mitigated: $($mitigated.Count))"
Write-Host "  Role conflicts:    $($roleConflicts.Count)"
Write-Host "  Leaver findings:   $(@($leaverFindings).Count)"
Write-Host ''
$sortedViolations | Format-Table user_id, rule_id, severity, activity_a, activity_b, status, control_id -AutoSize
