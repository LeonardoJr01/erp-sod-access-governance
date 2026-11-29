# Lessons Learned

**The rule set held up.** I have not changed any of the 16 rules so far. The
first run against the dataset produced the findings I expected, including the
role design flaw in the ERP administrator role.

**The hard part is agreement, not detection.** Writing the script was the easy
part. Deciding exactly what each person can do, and what each person can see,
is where the real effort goes. In my ERP experience, those decisions were made
informally with the leaders of each client company, case by case. They worked
at the time, but they were never written down as rules, so nobody could check
them later.

**Read access matters more than this model admits.** This project leaves
read-only access out of scope, because it rarely creates a fraud risk. In
practice, what a user could *see* (financial data, customer data, salaries)
was as much part of the conversation with client leaders as what they could
*do*. A next version should add a visibility layer, which would also connect
the model to data protection requirements such as the LGPD.

**What I would do differently in a real ERP:** turn the informal agreements
with each leader into a documented rule set *before* configuring access, and
have the leader approve the rules rather than individual user requests.
