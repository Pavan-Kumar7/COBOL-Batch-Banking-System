# COBOL Batch Banking System

A reconstructed portfolio project demonstrating batch account processing with COBOL. It reads fictional account and transaction CSV files, applies deposits and withdrawals, validates business rules, and writes account, audit, and exception reports.

> This is a learning demonstration, not a production banking application. It does not connect to real accounts or use real customer data.

## Technology
- COBOL (GnuCOBOL for local execution)
- Sequential CSV files
- JCL example for mainframe batch concepts
- Bash runner

## Project structure
- `src/BANKING.cob`: transaction-processing program
- `data/accounts.csv`: fictional opening balances
- `data/transactions.csv`: sample transactions
- `scripts/run.sh`: compile and run locally
- `jcl/BANKRUN.jcl`: illustrative z/OS JCL template
- `tests/test_scenarios.md`: test cases

## Run locally
Install GnuCOBOL 3.x, then from the repository root:

```bash
chmod +x scripts/run.sh
./scripts/run.sh
```

The program expects three arguments: account input path, transaction input path, and output directory. Currency values are integer cents to avoid floating-point rounding.

## Input formats
Accounts: `account_id,customer_name,balance_cents`
Transactions: `transaction_id,account_id,type,amount_cents`

Transaction type: `D` = deposit, `W` = withdrawal.

## Generated reports
- `output/updated_accounts.csv`
- `output/transaction_audit.csv`
- `output/exceptions.csv`

## Mainframe adaptation
The JCL is illustrative. Dataset names, compiler procedure, load library, DD mappings, and file interfaces must be adapted to the target z/OS environment. The local sample uses line-sequential CSV and command-line arguments, so it is not a drop-in z/OS deployment.

## Limitations
This sample does not implement authentication, encryption, concurrent transaction control, persistent database storage, regulatory controls, or production security.
