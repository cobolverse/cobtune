      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * LUHNCHK -- Luhn (mod 10) check digits.                         *
      * Component: lib (project.yaml). Pure: no files, no DISPLAY,     *
      * no CALLs. Contract: specs/implemented/luhn-check/SPEC.md       *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LUHNCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LEN                      PIC S9(4).
       01  WS-MIN-LEN                  PIC S9(4).
       01  WS-I                        PIC S9(4).
       01  WS-DIGIT                    PIC 9.
       01  WS-DOUBLED                  PIC 99.
       01  WS-SUM                      PIC 9(4).
       01  WS-QUOTIENT                 PIC 9(4).
       01  WS-REMAINDER                PIC 9.
       01  WS-DOUBLE-FLAG              PIC X.
           88  DOUBLE-THIS                 VALUE "Y".
           88  KEEP-THIS                   VALUE "N".
       01  WS-MAX-LEN                  PIC S9(4).
       LINKAGE SECTION.
       COPY LUHNREC.
       PROCEDURE DIVISION USING LUHN-REC.
       MAIN-LOGIC.
           PERFORM DISPATCH-OP
           GOBACK.

      * Every result is set here or below; nothing is left over from a
      * previous CALL.
       DISPATCH-OP.
           MOVE "00" TO LUHN-STATUS
           MOVE 0 TO LUHN-DIGITS
           MOVE 0 TO LUHN-CHECK-DIGIT
           EVALUATE TRUE
               WHEN LUHN-OP-VALIDATE
                   MOVE 2 TO WS-MIN-LEN
                   MOVE 19 TO WS-MAX-LEN
                   PERFORM MEASURE-NUMBER
                   IF LUHN-OK
                       PERFORM VALIDATE-NUMBER
                   END-IF
               WHEN LUHN-OP-COMPUTE
                   MOVE 1 TO WS-MIN-LEN
                   MOVE 18 TO WS-MAX-LEN
                   PERFORM MEASURE-NUMBER
                   IF LUHN-OK
                       PERFORM COMPUTE-CHECK-DIGIT
                   END-IF
               WHEN OTHER
                   SET LUHN-BAD-OP TO TRUE
           END-EVALUATE.

      * Count the digits before the first space; anything that is not a
      * digit, before or after it, is LUHN-BAD-CHAR. A full number has
      * 2-19 digits, a payload 1-18 (so payload + check digit <= 19).
       MEASURE-NUMBER.
           MOVE 0 TO WS-LEN
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > 32 OR LUHN-NUMBER(WS-I:1) = SPACE
               IF LUHN-NUMBER(WS-I:1) < "0"
                       OR LUHN-NUMBER(WS-I:1) > "9"
                   SET LUHN-BAD-CHAR TO TRUE
               END-IF
               ADD 1 TO WS-LEN
           END-PERFORM
           PERFORM VARYING WS-I FROM WS-I BY 1 UNTIL WS-I > 32
               IF LUHN-NUMBER(WS-I:1) NOT = SPACE
                   SET LUHN-BAD-CHAR TO TRUE
               END-IF
           END-PERFORM
           MOVE WS-LEN TO LUHN-DIGITS
           IF LUHN-OK
               IF WS-LEN < WS-MIN-LEN OR WS-LEN > WS-MAX-LEN
                   SET LUHN-BAD-LENGTH TO TRUE
               END-IF
           END-IF.

      * The last digit is the check digit: it is not doubled.
       VALIDATE-NUMBER.
           SET KEEP-THIS TO TRUE
           PERFORM SUM-DIGITS
           IF WS-REMAINDER NOT = 0
               SET LUHN-INVALID TO TRUE
           END-IF.

      * The check digit will go on the end, so the last digit of the
      * payload is the first one doubled. (DISPATCH-OP set it to 0.)
       COMPUTE-CHECK-DIGIT.
           SET DOUBLE-THIS TO TRUE
           PERFORM SUM-DIGITS
           IF WS-REMAINDER NOT = 0
               COMPUTE LUHN-CHECK-DIGIT = 10 - WS-REMAINDER
           END-IF.

      * Right to left, doubling every other digit (from WS-DOUBLE-FLAG);
      * a doubled digit over 9 counts as the sum of its two digits,
      * which is the same as subtracting 9.
       SUM-DIGITS.
           MOVE 0 TO WS-SUM
           PERFORM VARYING WS-I FROM WS-LEN BY -1 UNTIL WS-I < 1
               MOVE LUHN-NUMBER(WS-I:1) TO WS-DIGIT
               IF DOUBLE-THIS
                   COMPUTE WS-DOUBLED = WS-DIGIT * 2
                   IF WS-DOUBLED > 9
                       SUBTRACT 9 FROM WS-DOUBLED
                   END-IF
                   ADD WS-DOUBLED TO WS-SUM
                   SET KEEP-THIS TO TRUE
               ELSE
                   ADD WS-DIGIT TO WS-SUM
                   SET DOUBLE-THIS TO TRUE
               END-IF
           END-PERFORM
           DIVIDE WS-SUM BY 10 GIVING WS-QUOTIENT
               REMAINDER WS-REMAINDER.
