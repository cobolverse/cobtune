# Test cases: cardchk-cli

| ID | Case | Expected | Test |
|---|---|---|---|
| TC-CLI-001 | Valid and invalid numbers | VALID / INVALID lines | tests/golden/basic |
| TC-CLI-002 | `+payload` and `+ payload` | CHECK line with the digit appended | tests/golden/basic |
| TC-CLI-003 | Blank lines | skipped, not counted | tests/golden/basic |
| TC-CLI-004 | The TOTAL line | counts of each kind | tests/golden/basic, tests/golden/errors |
| TC-CLI-005 | Letters, dashes, wrong lengths, a bare `+` | ERROR lines with the reason | tests/golden/errors |
| TC-CLI-006 | Exit status | 0 without errors, 2 with | tests/golden/*.rc |
