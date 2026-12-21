# Test cases: grouped-numbers

| ID | Case | Expected |
|---|---|---|
| TC-GRP-001 | `4539 1488 0343 6467` | `VALID    4539 1488 0343 6467` |
| TC-GRP-002 | `4539-1488-0343-6467` and mixed `4539-1488 0343-6467` | VALID, shown as written |
| TC-GRP-003 | `4539 1488 0343 6468` | `INVALID  4539 1488 0343 6468` |
| TC-GRP-004 | `12--34`, `12  34`, `-1234`, `1234-` | ERROR not a number |
| TC-GRP-005 | `+ 7992 7398 71` | `CHECK    7992 7398 713` |
| TC-GRP-006 | 20 digits in groups | ERROR wrong length (20 digits) |
