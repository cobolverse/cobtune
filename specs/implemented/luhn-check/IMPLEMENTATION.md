# Implementation: luhn-check

- **Code:** `src/lib/LUHNCHK.cbl` (DISPATCH-OP, MEASURE-NUMBER,
  VALIDATE-NUMBER, COMPUTE-CHECK-DIGIT, SUM-DIGITS), `src/copy/LUHNREC.cpy`.
- **Tests:** unit cases in `tests/unit/LUHNCHK.cut` (each named by its ID),
  properties in `tests/property/LUHNPROP.cbl`.
- **Mutation score:** 100% (90 killed, 2 equivalent in
  `tests/mutation/equivalent.txt`). Mutation testing found five gaps in the
  first version (dead code and three untested boundaries), now fixed and tested.
- **Deviations from the spec:** none.
- **Follow-ups:** `specs/proposed/grouped-numbers`.
