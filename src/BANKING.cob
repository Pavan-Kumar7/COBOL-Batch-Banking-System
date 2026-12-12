       IDENTIFICATION DIVISION.
       PROGRAM-ID. BANKING.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCT-IN ASSIGN TO ACCT-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ACCT-STATUS.
           SELECT TXN-IN ASSIGN TO TXN-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS TXN-STATUS.
           SELECT ACCT-OUT ASSIGN TO ACCT-OUT-PATH
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT AUDIT-OUT ASSIGN TO AUDIT-PATH
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT EXCEPT-OUT ASSIGN TO EXCEPT-PATH
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD ACCT-IN.
       01 ACCT-LINE PIC X(200).
       FD TXN-IN.
       01 TXN-LINE PIC X(200).
       FD ACCT-OUT.
       01 ACCT-OUT-LINE PIC X(200).
       FD AUDIT-OUT.
       01 AUDIT-LINE PIC X(250).
       FD EXCEPT-OUT.
       01 EXCEPT-LINE PIC X(250).
       WORKING-STORAGE SECTION.
       01 ACCT-PATH PIC X(256).
       01 TXN-PATH PIC X(256).
       01 ACCT-OUT-PATH PIC X(256).
       01 AUDIT-PATH PIC X(256).
       01 EXCEPT-PATH PIC X(256).
       01 ACCT-STATUS PIC XX.
       01 TXN-STATUS PIC XX.
       01 ARG-COUNT PIC 9.
       01 ARG-1 PIC X(256).
       01 ARG-2 PIC X(256).
       01 ARG-3 PIC X(200).
       01 OUT-DIR PIC X(200).
       01 ACCT-COUNT PIC 9(4) COMP-5 VALUE 0.
       01 ACCT-IDX PIC 9(4) COMP-5.
       01 FOUND-IDX PIC 9(4) COMP-5.
       01 TXN-COUNT PIC 9(6) COMP-5 VALUE 0.
       01 ACCEPT-COUNT PIC 9(6) COMP-5 VALUE 0.
       01 REJECT-COUNT PIC 9(6) COMP-5 VALUE 0.
       01 ACCT-TABLE.
          05 ACCT-ENTRY OCCURS 1000 TIMES.
             10 ACCT-ID PIC X(12).
             10 CUST-NAME PIC X(40).
             10 ACCT-BAL PIC 9(10) COMP-3.
       01 IN-ACCT-ID PIC X(12).
       01 IN-CUST-NAME PIC X(40).
       01 IN-BAL PIC X(20).
       01 IN-TXN-ID PIC X(20).
       01 IN-TXN-ACCT PIC X(12).
       01 IN-TXN-TYPE PIC X.
       01 IN-AMOUNT PIC X(20).
       01 AMOUNT-NUM PIC 9(10) COMP-3.
       01 REASON-TEXT PIC X(60).
       01 STATUS-TEXT PIC X(10).
       01 BALANCE-EDIT PIC Z(9)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT ARG-COUNT FROM ARGUMENT-NUMBER
           IF ARG-COUNT NOT = 3
               DISPLAY "Usage: banking accounts.csv transactions.csv "
                   "output-directory"
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF
           ACCEPT ARG-1 FROM ARGUMENT-VALUE
           ACCEPT ARG-2 FROM ARGUMENT-VALUE
           ACCEPT ARG-3 FROM ARGUMENT-VALUE
           MOVE ARG-1 TO ACCT-PATH
           MOVE ARG-2 TO TXN-PATH
           MOVE ARG-3 TO OUT-DIR
           STRING FUNCTION TRIM(OUT-DIR)
               "/updated_accounts.csv" DELIMITED BY SIZE
               INTO ACCT-OUT-PATH
           END-STRING
           STRING FUNCTION TRIM(OUT-DIR)
               "/transaction_audit.csv" DELIMITED BY SIZE
               INTO AUDIT-PATH
           END-STRING
           STRING FUNCTION TRIM(OUT-DIR)
               "/exceptions.csv" DELIMITED BY SIZE
               INTO EXCEPT-PATH
           END-STRING
           PERFORM LOAD-ACCOUNTS
           IF ACCT-COUNT = 0
               DISPLAY "No accounts loaded; check account input."
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF
           PERFORM PROCESS-TRANSACTIONS
           PERFORM WRITE-ACCOUNTS
           DISPLAY "Accounts loaded: " ACCT-COUNT
           DISPLAY "Transactions: " TXN-COUNT
           DISPLAY "Accepted: " ACCEPT-COUNT
           DISPLAY "Rejected: " REJECT-COUNT
           IF REJECT-COUNT > 0
               MOVE 4 TO RETURN-CODE
           ELSE
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.
       LOAD-ACCOUNTS.
           OPEN INPUT ACCT-IN
           IF ACCT-STATUS NOT = "00"
               DISPLAY "Account file open failed: " ACCT-STATUS
               EXIT PARAGRAPH
           END-IF
           READ ACCT-IN
           PERFORM UNTIL ACCT-STATUS = "10"
               IF ACCT-STATUS = "00"
                   MOVE SPACES TO IN-ACCT-ID IN-CUST-NAME IN-BAL
                   UNSTRING ACCT-LINE DELIMITED BY ","
                       INTO IN-ACCT-ID IN-CUST-NAME IN-BAL
                   END-UNSTRING
                   IF IN-ACCT-ID NOT = SPACES
                       IF ACCT-COUNT < 1000
                           ADD 1 TO ACCT-COUNT
                           MOVE IN-ACCT-ID TO ACCT-ID(ACCT-COUNT)
                           MOVE IN-CUST-NAME TO
                               CUST-NAME(ACCT-COUNT)
                           COMPUTE ACCT-BAL(ACCT-COUNT) =
                               FUNCTION NUMVAL(IN-BAL)
                       END-IF
                   END-IF
               END-IF
               READ ACCT-IN
           END-PERFORM
           CLOSE ACCT-IN.
       PROCESS-TRANSACTIONS.
           OPEN INPUT TXN-IN
           IF TXN-STATUS NOT = "00"
               DISPLAY "Transaction file open failed: " TXN-STATUS
               EXIT PARAGRAPH
           END-IF
           OPEN OUTPUT AUDIT-OUT
           OPEN OUTPUT EXCEPT-OUT
           MOVE "transaction_id,account_id,type,amount_cents,status"
               TO AUDIT-LINE
           WRITE AUDIT-LINE
           MOVE "transaction_id,account_id,reason" TO EXCEPT-LINE
           WRITE EXCEPT-LINE
           READ TXN-IN
           PERFORM UNTIL TXN-STATUS = "10"
               IF TXN-STATUS = "00"
                   ADD 1 TO TXN-COUNT
                   PERFORM PROCESS-ONE
               END-IF
               READ TXN-IN
           END-PERFORM
           CLOSE TXN-IN
           CLOSE AUDIT-OUT
           CLOSE EXCEPT-OUT.
       PROCESS-ONE.
           MOVE SPACES TO IN-TXN-ID IN-TXN-ACCT IN-TXN-TYPE
               IN-AMOUNT REASON-TEXT
           UNSTRING TXN-LINE DELIMITED BY ","
               INTO IN-TXN-ID IN-TXN-ACCT IN-TXN-TYPE IN-AMOUNT
           END-UNSTRING
           COMPUTE AMOUNT-NUM = FUNCTION NUMVAL(IN-AMOUNT)
           MOVE 0 TO FOUND-IDX
           PERFORM VARYING ACCT-IDX FROM 1 BY 1
               UNTIL ACCT-IDX > ACCT-COUNT
               IF ACCT-ID(ACCT-IDX) = IN-TXN-ACCT
                   MOVE ACCT-IDX TO FOUND-IDX
                   EXIT PERFORM
               END-IF
           END-PERFORM
           EVALUATE TRUE
             WHEN IN-TXN-ID = SPACES
               MOVE "Missing transaction ID" TO REASON-TEXT
             WHEN FOUND-IDX = 0
               MOVE "Unknown account ID" TO REASON-TEXT
             WHEN AMOUNT-NUM = 0
               MOVE "Amount must be positive" TO REASON-TEXT
             WHEN IN-TXN-TYPE = "D"
               ADD AMOUNT-NUM TO ACCT-BAL(FOUND-IDX)
             WHEN IN-TXN-TYPE = "W"
               IF AMOUNT-NUM > ACCT-BAL(FOUND-IDX)
                   MOVE "Insufficient funds" TO REASON-TEXT
               ELSE
                   SUBTRACT AMOUNT-NUM FROM ACCT-BAL(FOUND-IDX)
               END-IF
             WHEN OTHER
               MOVE "Invalid type; use D or W" TO REASON-TEXT
           END-EVALUATE
           IF REASON-TEXT = SPACES
               MOVE "ACCEPTED" TO STATUS-TEXT
               ADD 1 TO ACCEPT-COUNT
           ELSE
               MOVE "REJECTED" TO STATUS-TEXT
               ADD 1 TO REJECT-COUNT
               MOVE SPACES TO EXCEPT-LINE
               STRING FUNCTION TRIM(IN-TXN-ID) ","
                   FUNCTION TRIM(IN-TXN-ACCT) ","
                   FUNCTION TRIM(REASON-TEXT)
                   DELIMITED BY SIZE INTO EXCEPT-LINE
               END-STRING
               WRITE EXCEPT-LINE
           END-IF
           MOVE SPACES TO AUDIT-LINE
           STRING FUNCTION TRIM(IN-TXN-ID) ","
               FUNCTION TRIM(IN-TXN-ACCT) ","
               IN-TXN-TYPE ","
               FUNCTION TRIM(IN-AMOUNT) ","
               FUNCTION TRIM(STATUS-TEXT)
               DELIMITED BY SIZE INTO AUDIT-LINE
           END-STRING
           WRITE AUDIT-LINE.
       WRITE-ACCOUNTS.
           OPEN OUTPUT ACCT-OUT
           MOVE "account_id,customer_name,balance_cents"
               TO ACCT-OUT-LINE
           WRITE ACCT-OUT-LINE
           PERFORM VARYING ACCT-IDX FROM 1 BY 1
               UNTIL ACCT-IDX > ACCT-COUNT
               MOVE ACCT-BAL(ACCT-IDX) TO BALANCE-EDIT
               MOVE SPACES TO ACCT-OUT-LINE
               STRING FUNCTION TRIM(ACCT-ID(ACCT-IDX)) ","
                   FUNCTION TRIM(CUST-NAME(ACCT-IDX)) ","
                   FUNCTION TRIM(BALANCE-EDIT)
                   DELIMITED BY SIZE INTO ACCT-OUT-LINE
               END-STRING
               WRITE ACCT-OUT-LINE
           END-PERFORM
           CLOSE ACCT-OUT.
