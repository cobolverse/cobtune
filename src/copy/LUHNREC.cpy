      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * LUHNREC -- the call interface of LUHNCHK.                      *
      * Set LUHN-OP and LUHN-NUMBER, CALL "LUHNCHK" USING LUHN-REC,    *
      * then read LUHN-STATUS, LUHN-DIGITS and LUHN-CHECK-DIGIT.       *
      * Contract: specs/implemented/luhn-check/SPEC.md                 *
      *================================================================*
       01  LUHN-REC.
      *    What to do: check a full number, or work out a check digit.
           05  LUHN-OP                 PIC X(8).
               88  LUHN-OP-VALIDATE        VALUE "VALIDATE".
               88  LUHN-OP-COMPUTE         VALUE "COMPUTE".
      *    Digits only, left-justified, ended by the first space.
           05  LUHN-NUMBER             PIC X(32).
      *    Out: how many digits LUHN-NUMBER held.
           05  LUHN-DIGITS             PIC 9(2).
      *    Out (COMPUTE): the digit to append to LUHN-NUMBER.
           05  LUHN-CHECK-DIGIT        PIC 9.
      *    Out: the result.
           05  LUHN-STATUS             PIC X(2).
               88  LUHN-OK                 VALUE "00".
               88  LUHN-INVALID            VALUE "10".
               88  LUHN-BAD-CHAR           VALUE "20".
               88  LUHN-BAD-LENGTH         VALUE "21".
               88  LUHN-BAD-OP             VALUE "90".
