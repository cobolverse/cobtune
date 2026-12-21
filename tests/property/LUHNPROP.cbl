      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * LUHNPROP -- property-based tests for LUHNCHK.                  *
      * Random payloads, then the invariants Luhn promises:            *
      *   P1  payload + its check digit always VALIDATEs     TC-LUHN-P1*
      *   P2  changing any one digit makes it INVALID        TC-LUHN-P2*
      *   P3  swapping two adjacent, different digits makes  TC-LUHN-P3*
      *       it INVALID, except 09 <-> 90 (Luhn's blind spot)         *
      *   P4  a non-digit anywhere is BAD-CHAR               TC-LUHN-P4*
      * PROP_SEED (env) picks the run; PROP_CASES the count. Every     *
      * failure prints the seed and the input, so it can be replayed.  *
      * The generator is a plain LCG, not FUNCTION RANDOM: the same    *
      * seed gives the same cases on every compiler.                   *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LUHNPROP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LUHNREC.
       01  WS-SEED-TXT                 PIC X(9).
       01  WS-SEED                     PIC 9(9) VALUE 0.
       01  WS-CASES-TXT                PIC X(6).
       01  WS-CASES                    PIC 9(6) VALUE 0.
       01  WS-CASE                     PIC 9(6) VALUE 0.
       01  WS-FAILS                    PIC 9(6) VALUE 0.
       01  WS-STATE                    PIC 9(20).
       01  WS-QUOT                     PIC 9(20).
       01  WS-BELOW                    PIC 99.
       01  WS-PICK                     PIC 99.
       01  WS-LEN                      PIC 99.
       01  WS-POS                      PIC 99.
       01  WS-I                        PIC 99.
       01  WS-DIGIT                    PIC 9.
       01  WS-OTHER                    PIC 9.
       01  WS-PAYLOAD                  PIC X(32).
       01  WS-FULL                     PIC X(32).
       01  WS-MUTANT                   PIC X(32).
       01  WS-PAIR                     PIC XX.
       01  WS-PROPERTY                 PIC XX.
       01  WS-JUNK-CHARS               PIC X(8) VALUE "A-.x/Z#*".
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           ACCEPT WS-SEED-TXT FROM ENVIRONMENT "PROP_SEED"
           IF WS-SEED-TXT NOT = SPACES
               MOVE FUNCTION NUMVAL(WS-SEED-TXT) TO WS-SEED
           ELSE
               MOVE 20261220 TO WS-SEED
           END-IF
           ACCEPT WS-CASES-TXT FROM ENVIRONMENT "PROP_CASES"
           IF WS-CASES-TXT NOT = SPACES
               MOVE FUNCTION NUMVAL(WS-CASES-TXT) TO WS-CASES
           ELSE
               MOVE 5000 TO WS-CASES
           END-IF
           MOVE WS-SEED TO WS-STATE
           PERFORM RUN-CASE
               VARYING WS-CASE FROM 1 BY 1 UNTIL WS-CASE > WS-CASES
           IF WS-FAILS > 0
               DISPLAY "PROPERTIES FAILED: " WS-FAILS " of " WS-CASES
                   " cases, PROP_SEED=" WS-SEED
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "PROPERTIES OK: " WS-CASES
                   " cases, PROP_SEED=" WS-SEED
               MOVE 0 TO RETURN-CODE
           END-IF
           STOP RUN.

       RUN-CASE.
           PERFORM MAKE-PAYLOAD
           PERFORM CHECK-P1
           PERFORM CHECK-P2
           PERFORM CHECK-P3
           PERFORM CHECK-P4.

      * 1 to 18 random digits.
       MAKE-PAYLOAD.
           MOVE SPACES TO WS-PAYLOAD
           MOVE 18 TO WS-BELOW
               PERFORM PICK-BELOW
               COMPUTE WS-LEN = WS-PICK + 1
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-LEN
               MOVE 10 TO WS-BELOW
               PERFORM PICK-BELOW
               MOVE WS-PICK TO WS-DIGIT
               MOVE WS-DIGIT TO WS-PAYLOAD(WS-I:1)
           END-PERFORM.

       CHECK-P1.
           MOVE "P1" TO WS-PROPERTY
           MOVE "COMPUTE" TO LUHN-OP
           MOVE WS-PAYLOAD TO LUHN-NUMBER
           CALL "LUHNCHK" USING LUHN-REC
           IF NOT LUHN-OK
               MOVE WS-PAYLOAD TO WS-MUTANT
               PERFORM REPORT-FAILURE
           END-IF
           MOVE WS-PAYLOAD TO WS-FULL
           MOVE LUHN-CHECK-DIGIT TO WS-FULL(WS-LEN + 1:1)
           MOVE WS-FULL TO WS-MUTANT
           PERFORM VALIDATE-MUTANT
           IF NOT LUHN-OK
               PERFORM REPORT-FAILURE
           END-IF.

       CHECK-P2.
           MOVE "P2" TO WS-PROPERTY
           MOVE WS-FULL TO WS-MUTANT
           COMPUTE WS-BELOW = WS-LEN + 1
           PERFORM PICK-BELOW
           COMPUTE WS-POS = WS-PICK + 1
           MOVE WS-MUTANT(WS-POS:1) TO WS-DIGIT
           MOVE 9 TO WS-BELOW
           PERFORM PICK-BELOW
           COMPUTE WS-OTHER = FUNCTION MOD(WS-DIGIT + WS-PICK + 1, 10)
           MOVE WS-OTHER TO WS-MUTANT(WS-POS:1)
           PERFORM VALIDATE-MUTANT
           IF NOT LUHN-INVALID
               PERFORM REPORT-FAILURE
           END-IF.

       CHECK-P3.
           MOVE "P3" TO WS-PROPERTY
           MOVE WS-FULL TO WS-MUTANT
           MOVE WS-LEN TO WS-BELOW
           PERFORM PICK-BELOW
           COMPUTE WS-POS = WS-PICK + 1
           MOVE WS-MUTANT(WS-POS:2) TO WS-PAIR
           IF WS-PAIR(1:1) NOT = WS-PAIR(2:1)
                   AND WS-PAIR NOT = "09" AND WS-PAIR NOT = "90"
               MOVE WS-PAIR(2:1) TO WS-MUTANT(WS-POS:1)
               MOVE WS-PAIR(1:1) TO WS-MUTANT(WS-POS + 1:1)
               PERFORM VALIDATE-MUTANT
               IF NOT LUHN-INVALID
                   PERFORM REPORT-FAILURE
               END-IF
           END-IF.

       CHECK-P4.
           MOVE "P4" TO WS-PROPERTY
           MOVE WS-FULL TO WS-MUTANT
           COMPUTE WS-BELOW = WS-LEN + 1
           PERFORM PICK-BELOW
           COMPUTE WS-POS = WS-PICK + 1
           MOVE 8 TO WS-BELOW
           PERFORM PICK-BELOW
           COMPUTE WS-I = WS-PICK + 1
           MOVE WS-JUNK-CHARS(WS-I:1) TO WS-MUTANT(WS-POS:1)
           PERFORM VALIDATE-MUTANT
           IF NOT LUHN-BAD-CHAR
               PERFORM REPORT-FAILURE
           END-IF.

      * WS-PICK = a number from 0 to WS-BELOW - 1. The LCG is glibc's
      * TYPE_0 rand(): state = (state * 1103515245 + 12345) mod 2**31.
       PICK-BELOW.
           COMPUTE WS-STATE = WS-STATE * 1103515245 + 12345
           DIVIDE WS-STATE BY 2147483648 GIVING WS-QUOT
               REMAINDER WS-STATE
           COMPUTE WS-QUOT = WS-STATE * WS-BELOW
           DIVIDE WS-QUOT BY 2147483648 GIVING WS-PICK.

       VALIDATE-MUTANT.
           MOVE "VALIDATE" TO LUHN-OP
           MOVE WS-MUTANT TO LUHN-NUMBER
           CALL "LUHNCHK" USING LUHN-REC.

       REPORT-FAILURE.
           ADD 1 TO WS-FAILS
           IF WS-FAILS <= 10
               DISPLAY "FAIL " WS-PROPERTY " case " WS-CASE
                   " input [" FUNCTION TRIM(WS-MUTANT) "] status "
                   LUHN-STATUS " PROP_SEED=" WS-SEED
           END-IF.
