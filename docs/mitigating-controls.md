# Mitigating Controls

Not every conflict can be removed. In small finance teams the same person often has to cover two duties. In that case the conflict is **accepted** and a compensating control is put in place. Acceptance is a risk decision, not a technical one.

## When a conflict may be accepted

All of the following must be true:

1. Removing the access would stop a business process (documented by the process owner).
2. A compensating control exists, performed by **someone other than the user**.
3. The control produces evidence that can be reviewed later.
4. Acceptance has an expiry date (maximum 12 months). It is re-evaluated at every quarterly review.
5. Critical conflicts require CFO approval. High and Medium require the process owner.

A control performed by the conflicted user, or one without evidence, is not a control.

## Current accepted conflicts

| Control | Rule | User | Compensating control | Owner | Frequency | Valid until |
|---|---|---|---|---|---|---|
| MC-01 | R03 Invoice posted and approved by same person | U007 | Controller reviews all payments approved by U007 for invoices U007 also posted | U009 | Monthly | 2027-06-30 |
| MC-02 | R10 Tax parameters + NF-e issuance | U014 | External tax manager reviews the tax parameter change log against NF-e issued by U014 | U009 | Quarterly | 2027-03-31 |
| MC-03 | R16 User admin + audit log settings | U018 | Audit log forwarded to read-only storage outside U018's control; CFO reviews user/profile and audit-setting changes | U001 | Monthly | 2027-06-30 |

Source of truth: [`data/mitigating_controls.csv`](../data/mitigating_controls.csv). The detection script only treats a violation as `Mitigated` when a control exists for that exact rule and user **and** has not expired on the reference date. Run it with `-AsOf 2027-07-01` to see all three return to `Open`.

## Why MC-03 matters

R16 is a role design flaw: the ERP administrator role can change users and disable the audit trail. The real fix is to split the role. Until that happens, the compensating control moves the evidence (logs) out of the administrator's reach, which is the only way a review of that person's actions can be trusted.

In my ERP experience, the leaders of each client company validated the access
changes the support team made, and every change was recorded in a ticket with
its full details. That ticket trail was the evidence. Its limit is that the
validation came from the same leader who requested the change, so it confirmed
the request was fulfilled, not that the resulting access was safe.
