# Access Review Process

Two reviews run together every quarter:

- **SoD review** — are there users whose combined access breaks a rule?
- **User access recertification** — does each user still need each role?

The first catches toxic combinations. The second catches access that is no longer needed, which is how most combinations appear in the first place.

## Roles and responsibilities

| Activity | IT / ERP support | Line manager | Process owner | Internal control / CFO |
|---|---|---|---|---|
| Extract access data and run the detection script | **R** | | | A |
| Certify each direct report's roles (keep / remove) | | **R/A** | | I |
| Decide on each SoD violation (remove / mitigate) | | C | **R/A** | C (A for Critical) |
| Execute removals | **R** | | | I |
| Verify removals and archive evidence | | | | **R/A** |

R = responsible, A = accountable, C = consulted, I = informed. IT executes but never decides. That separation is the point of the process.

## Quarterly cycle

| Week | Step | Output |
|---|---|---|
| 1 | Extract users, roles and assignments from the ERP. Run `Get-SoDViolations.ps1`. Regenerate the workbook | `output/*.csv`, `sod-matrix.xlsx` |
| 1 | Send each manager the list of their direct reports' roles | Certification request |
| 2–3 | Managers certify; process owners decide on each violation | Signed decisions |
| 3 | IT removes access marked for removal | Change tickets |
| 4 | Re-run the script and confirm removed access is gone. Review expiring mitigating controls | Before/after evidence |

## Event-driven checks (outside the quarterly cycle)

| Event | Check |
|---|---|
| New access request (joiner or mover) | Run the rule check for the user **before** granting. A request that creates a conflict needs process owner approval |
| Role change (mover) | Remove the previous role's access by default. Keeping it requires a new request |
| Termination (leaver) | Disable the account on the last working day. U012 in this dataset shows what happens otherwise |
| Coverage for vacation/absence | Temporary access with an end date set at grant time |

## Evidence kept per cycle

- Raw extract and script output with the run date
- Manager certifications
- Process owner decisions on each violation
- Change tickets for removals
- Re-run output showing the removals took effect

## Metrics

- Open Critical violations (target: 0)
- Days from detection to removal, by severity
- % of certifications completed on time
- Number of leavers with active access (target: 0)
