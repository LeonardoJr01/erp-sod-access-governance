# Methodology

## 1. Scope

Vereda Distribuidora S.A. (fictitious) is a mid-sized wholesale distributor with about 120 employees and a single ERP covering purchasing, inventory, sales, billing (NF-e), finance, tax and accounting. The analysis covers the ten business processes below plus ERP administration.

| Process | Modules |
|---|---|
| Procure-to-pay | Purchasing, Master Data, Inventory, Accounts Payable, Treasury |
| Order-to-cash | Sales, Billing, Accounts Receivable |
| Record-to-report | General Ledger, Tax |
| Access administration | ERP Administration |

Out of scope: payroll/HR, production, and infrastructure access outside the ERP.

## 2. Activities

An activity is the smallest unit of access that carries business risk (create, change, approve, execute, reconcile). Activities were derived by walking each process end to end and asking at every step: *"who can initiate, who can authorise, who records, who holds the asset, who reconciles?"* Those are the five classic duties that should be separated.

Read-only access was deliberately left out. It rarely creates an SoD risk and including it inflates the matrix.

## 3. Rules

A rule exists when one person holding both activities could **commit and conceal** an error or fraud without another person being involved. Each rule records:

- the risk in one sentence,
- the risk type: *Fraud*, *Error*, *Concealment* or *Privilege abuse*,
- the severity,
- the rationale.

Rules are defined between activities, never between roles, so they survive role redesign.

The `ANY` wildcard (rule R15) means "any business activity" — every activity outside `ADM-*`. It encodes a principle rather than a pair: whoever administers access must not use it.

## 4. Severity

<!-- TODO (Leo): check whether you agree with each rating. Change it if you don't, and say why. -->

| Severity | Criteria | Expected response |
|---|---|---|
| Critical | Money or assets can leave the company directly, or the audit trail can be removed | Remove access within 5 business days. Mitigation only with CFO approval |
| High | Fraud or material error possible, but a later control in the process may still catch it | Remove or mitigate within 30 days |
| Medium | Weakens a control without directly enabling loss | Mitigate or accept with documented rationale |

## 5. Role design

Roles were designed so that **no single role breaks a rule**. The analysis still found one exception (`ROL-ERP-ADMIN`, rule R16), which is reported separately as a role design flaw because it affects everyone who receives that role.

## 6. Limitations

- The model assumes access is granted only through roles. Direct user-level permissions in a real ERP must be extracted and modelled as single-user roles.
- Rules capture pairs. Some fraud schemes need three activities; those are covered indirectly because each pair inside the triplet is already a rule.
- Detection shows that a user *can* do both activities, not that they *did*. Transaction-level analysis (who actually posted and approved the same document) is the natural next step.
