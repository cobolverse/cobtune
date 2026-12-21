# Test cases: luhn-check

| ID | Case | Expected | Test |
|---|---|---|---|
| TC-LUHN-001 | A valid 16-digit card number | OK, 16 digits | tests/unit/LUHNCHK.cut |
| TC-LUHN-002 | Last digit off by one | INVALID | tests/unit/LUHNCHK.cut |
| TC-LUHN-003 | 79927398713 (the textbook example), and ...710 | OK, INVALID | tests/unit/LUHNCHK.cut |
| TC-LUHN-004 | Doubled digits over 9: 59, 95, 18 | OK, INVALID, OK | tests/unit/LUHNCHK.cut |
| TC-LUHN-005 | COMPUTE 7992739871 | check digit 3 | tests/unit/LUHNCHK.cut |
| TC-LUHN-006 | COMPUTE where the sum is already a multiple of 10 | check digit 0 | tests/unit/LUHNCHK.cut |
| TC-LUHN-007 | A letter or dash in the number | BAD-CHAR | tests/unit/LUHNCHK.cut |
| TC-LUHN-008 | Anything after the first space, up to column 32 | BAD-CHAR, digits before it | tests/unit/LUHNCHK.cut |
| TC-LUHN-009 | Length limits: 1, 2, 19, 20 to validate; 18, 19 to compute | BAD-LENGTH outside 2-19 / 1-18 | tests/unit/LUHNCHK.cut |
| TC-LUHN-010 | Empty number | BAD-LENGTH, 0 digits | tests/unit/LUHNCHK.cut |
| TC-LUHN-011 | Unknown op | BAD-OP, 0 digits | tests/unit/LUHNCHK.cut |
| TC-LUHN-012 | No output survives from the previous call | check digit reset | tests/unit/LUHNCHK.cut |
| TC-LUHN-013 | All 32 columns are digits | BAD-LENGTH, 32 digits | tests/unit/LUHNCHK.cut |

## Properties

Checked over random payloads by `tests/property/LUHNPROP.cbl` (5,000 cases per
run; `PROP_SEED` replays one):

| ID | Property |
|---|---|
| TC-LUHN-P1 | A payload followed by its computed check digit validates. |
| TC-LUHN-P2 | Changing any one digit of a valid number makes it invalid. |
| TC-LUHN-P3 | Swapping two adjacent, different digits makes it invalid, except 09 and 90. |
| TC-LUHN-P4 | A non-digit anywhere is BAD-CHAR. |
