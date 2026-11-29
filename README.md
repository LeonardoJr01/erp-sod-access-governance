# ERP Segregation of Duties (SoD) — Access Governance

Segregation of Duties model for the ERP of a fictitious Brazilian distributor, **Vereda Distribuidora S.A.**: conflict rules, role design, violation detection, mitigating controls and a periodic access review process.

> All people, companies and data in this repository are fictitious. No real company data was used.

## The problem

In most mid-sized companies, ERP access is granted ticket by ticket: a manager asks, IT support creates the user or adds a profile. Each request looks reasonable on its own. Over time, people change roles, cover for colleagues on vacation and keep the extra access. The result is users who can, for example, **create a vendor and approve its payment** — the textbook setup for vendor fraud.

Nobody notices because the provisioning process checks *whether the request was approved*, not *what the combination of access allows*. This project adds that missing layer.

## Approach

The model is built in layers, the same way enterprise tools (SAP GRC, SailPoint, Saviynt) structure SoD:

```
Activities (25)  ->  Roles (18)  ->  User assignments (18 users)
       |
  SoD rules (16)  ->  Violations  ->  Mitigating controls  ->  Periodic review
```

| Layer | File | What it holds |
|---|---|---|
| Activities | [`data/activities.csv`](data/activities.csv) | Atomic ERP functions across purchasing, AP, treasury, inventory, sales, billing, AR, tax, GL and ERP administration |
| Roles | [`data/roles.csv`](data/roles.csv), [`data/role_activities.csv`](data/role_activities.csv) | Business roles and the activities each one grants |
| Rules | [`data/sod_rules.csv`](data/sod_rules.csv) | Pairs of activities that one person must not hold, with risk, severity and rationale |
| Assignments | [`data/users.csv`](data/users.csv), [`data/user_roles.csv`](data/user_roles.csv) | Fictitious users and the roles granted to them |
| Mitigation | [`data/mitigating_controls.csv`](data/mitigating_controls.csv) | Compensating controls for conflicts the business formally accepted |

Rules are defined between **activities**, not roles. Roles change often; the underlying risk ("whoever pays should not create the payee") does not. The detection engine expands user → role → activity and evaluates the rules on the result.

Brazil-specific risks are included on purpose: tax parameter manipulation (CFOP/NCM/rates) combined with NF-e issuance (R10), and CNAB bank remittance combined with vendor bank data changes (R02).

## Running the analysis

Requirements: Windows PowerShell 5.1 or PowerShell 7+.

```powershell
.\scripts\Get-SoDViolations.ps1
.\scripts\Get-SoDViolations.ps1 -AsOf 2027-07-01   # see what happens when controls expire
```

Outputs in [`output/`](output/):

- `violations.csv` — user-level conflicts, `Open` or `Mitigated`
- `role_conflicts.csv` — conflicts built into a single role (role design flaws)
- `leaver_findings.csv` — terminated users who still hold roles

The visual workbook [`matrix/sod-matrix.xlsx`](matrix/sod-matrix.xlsx) (rule matrix, role combination matrix, violations and summary) is generated from the same CSVs:

```bash
python tools/build_matrix.py --as-of 2026-11-18
```

## Results

| Finding | Count | Detail |
|---|---|---|
| Open critical violations | 3 | Vendor master + payment approval (R01), remittance + bank reconciliation (R13), ERP support analyst holding a business function (R15) |
| Open high violations | 2 | Buyer approving own POs (R05), AR receipt + write-off on a terminated user (R12) |
| Mitigated violations | 3 | Small-team conflicts formally accepted with compensating controls (MC-01..MC-03) |
| Role design flaw | 1 | `ROL-ERP-ADMIN` combines user administration with audit log settings (R16) |
| Leaver finding | 2 roles | Terminated user U012 still holds AR access |

The R15 finding is the one that matters most to me: it is the **ERP support analyst** — the person who executes access requests — who accumulated a business role while covering for a colleague. The control gap sits in the provisioning function itself.

## Grounded in real ERP operations

Before moving into security, I worked as an ERP analyst, and access administration was part of my
daily work. I created ERP users, granted their access and maintained it as
responsibilities changed. I also read ERP logs to investigate access issues
and user activity.

Before creating a user, I aligned with the client supervisor on who
would perform each action in the process: who would register, who would
approve and who would execute. I then configured access to match that
agreement.

Looking back, that alignment was an informal segregation of duties. The rules
existed only in conversations with each supervisor, not in a documented model,
so nothing checked them again when people changed roles or covered for
colleagues. This project is the structure I would put in its place: rules
defined once, checked automatically and reviewed on a schedule.

## Governance

- [Methodology](docs/methodology.md) — how activities, rules and severities were defined
- [Mitigating controls](docs/mitigating-controls.md) — when a conflict may be accepted and what that requires
- [Access review process](docs/access-review-process.md) — quarterly SoD review and user access recertification
- [Framework mapping](docs/framework-mapping.md) — ISO/IEC 27001:2022, NIST SP 800-53 and CIS Controls v8
- [Lessons learned](docs/lessons-learned.md)

## Repository structure

```
data/        source of truth (CSV)
scripts/     detection engine (PowerShell)
tools/       workbook generator (Python)
matrix/      generated workbook
output/      generated findings
docs/        governance documentation
evidence/    screenshots of runs
```

## Next step

Map each role to an Active Directory group in my [AD IAM security lab](https://github.com/LeonardoJr01/ad-iam-security-lab) (e.g. `GRP-ERP-AP-Approver`) and detect SoD conflicts directly from AD group membership.

## Author

Leonardo Junior. https://www.linkedin.com/in/leonardo-junior-/
