# Test scenarios

| Transaction | Expected result |
|---|---|
| TXN0001 deposit 25,000 cents into 100001 | Accepted |
| TXN0002 withdraw 10,000 cents from 100002 | Accepted |
| TXN0003 withdraw 300,000 cents from 100003 | Rejected: insufficient funds |
| TXN0004 deposit to account 999999 | Rejected: unknown account |
| TXN0005 deposit 15,000 cents into 100004 | Accepted |
| TXN0006 uses transaction type X | Rejected: invalid type |

Expected sample summary: 3 accepted, 3 rejected.

## Manual verification
1. Run `./scripts/run.sh`.
2. Inspect `output/transaction_audit.csv`.
3. Inspect `output/exceptions.csv`.
4. Confirm rejected transactions did not alter account balances.

All supplied account names and values are fictional.
