# Framework Mapping

How this project maps to common control frameworks. Control names are summarised. Check the official text before citing them.

## ISO/IEC 27001:2022 — Annex A

| Control | Title | How this project addresses it |
|---|---|---|
| 5.3 | Segregation of duties | SoD rules, role design, violation detection |
| 5.15 | Access control | Role-based access model with documented rules |
| 5.16 | Identity management | User lifecycle data (status, hire and termination dates) |
| 5.18 | Access rights | Quarterly recertification, joiner/mover/leaver checks |
| 8.2 | Privileged access rights | ERP admin and support roles flagged as privileged. R15/R16 rules |
| 8.15 | Logging | MC-03 protects the ERP audit log from the administrator |

## NIST SP 800-53 Rev. 5

| Control | Title | How this project addresses it |
|---|---|---|
| AC-2 | Account Management | Leaver findings, lifecycle checks |
| AC-5 | Separation of Duties | Rule set and detection |
| AC-6 | Least Privilege | Role design and recertification |
| AU-6 | Audit Record Review | Mitigating controls based on log review |

## CIS Controls v8

| Safeguard | Title | How this project addresses it |
|---|---|---|
| 5.3 | Disable dormant accounts | Leaver findings |
| 6.1 | Establish an access granting process | Pre-grant rule check in the review process |
| 6.2 | Establish an access revoking process | Mover and leaver checks |
| 6.8 | Define and maintain role-based access control | Role catalogue and role-level conflict detection |
