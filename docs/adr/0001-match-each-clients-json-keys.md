---
status: accepted
---

# Match each client's existing JSON keys

The wired screens already disagree with each other. Contacts and item and ledger updates speak database column names. Departments, designations, and user groups speak camelCase attribute names. The server accepts and returns the keys each of those clients already sends and reads, instead of moving every screen onto one contract.

One snake_case contract, or leaving the controllers alone and fixing the Flutter repositories, would have been smaller on the server. Both were rejected because this pass is about making the current app work without rewriting those screens.
