      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * CARDCHK -- checks card and account numbers from stdin.         *
      * Component: app (project.yaml). One number per line:            *
      *   4539148803436467     ->  VALID    4539148803436467           *
      *   + 7992739871         ->  CHECK    79927398713                *
      * Contract: specs/implemented/cardchk-cli/SPEC.md                *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CARDCHK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO KEYBOARD
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC                      PIC X(80).
       WORKING-STORAGE SECTION.
       COPY LUHNREC.
       01  WS-EOF                      PIC X VALUE "N".
           88  AT-EOF                      VALUE "Y".
       01  WS-LINE                     PIC X(80).
       01  WS-RESULT                   PIC X(40).
       01  WS-COUNTS.
           05  WS-TOTAL                PIC 9(6) VALUE 0.
           05  WS-VALID                PIC 9(6) VALUE 0.
           05  WS-INVALID              PIC 9(6) VALUE 0.
           05  WS-ERRORS               PIC 9(6) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           OPEN INPUT IN-FILE
           PERFORM READ-LINE
           PERFORM UNTIL AT-EOF
               PERFORM CHECK-LINE
               PERFORM READ-LINE
           END-PERFORM
           CLOSE IN-FILE
           DISPLAY "TOTAL " WS-TOTAL " VALID " WS-VALID
               " INVALID " WS-INVALID " ERROR " WS-ERRORS
           IF WS-ERRORS > 0
               MOVE 2 TO RETURN-CODE
           ELSE
               MOVE 0 TO RETURN-CODE
           END-IF
           STOP RUN.

       READ-LINE.
           READ IN-FILE INTO WS-LINE
               AT END SET AT-EOF TO TRUE
           END-READ.

      * Blank lines are skipped; a leading "+" asks for a check digit.
       CHECK-LINE.
           IF WS-LINE NOT = SPACES
               ADD 1 TO WS-TOTAL
               IF WS-LINE(1:1) = "+"
                   MOVE "COMPUTE" TO LUHN-OP
                   MOVE FUNCTION TRIM(WS-LINE(2:)) TO LUHN-NUMBER
               ELSE
                   MOVE "VALIDATE" TO LUHN-OP
                   MOVE FUNCTION TRIM(WS-LINE) TO LUHN-NUMBER
               END-IF
               CALL "LUHNCHK" USING LUHN-REC
               PERFORM REPORT-RESULT
           END-IF.

       REPORT-RESULT.
           EVALUATE TRUE
               WHEN LUHN-OK AND LUHN-OP-COMPUTE
                   ADD 1 TO WS-VALID
                   DISPLAY "CHECK    " FUNCTION TRIM(LUHN-NUMBER)
                       LUHN-CHECK-DIGIT
               WHEN LUHN-OK
                   ADD 1 TO WS-VALID
                   DISPLAY "VALID    " FUNCTION TRIM(LUHN-NUMBER)
               WHEN LUHN-INVALID
                   ADD 1 TO WS-INVALID
                   DISPLAY "INVALID  " FUNCTION TRIM(LUHN-NUMBER)
               WHEN LUHN-BAD-CHAR
                   ADD 1 TO WS-ERRORS
                   DISPLAY "ERROR    not a number: "
                       FUNCTION TRIM(WS-LINE)
               WHEN LUHN-BAD-LENGTH
                   ADD 1 TO WS-ERRORS
                   DISPLAY "ERROR    wrong length (" LUHN-DIGITS
                       " digits): " FUNCTION TRIM(WS-LINE)
               WHEN OTHER
                   ADD 1 TO WS-ERRORS
                   DISPLAY "ERROR    status " LUHN-STATUS ": "
                       FUNCTION TRIM(WS-LINE)
           END-EVALUATE.
