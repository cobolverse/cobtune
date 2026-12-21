# Design: grouped-numbers

## Components

`app` only. A new paragraph in CARDCHK copies the line's digits into
`LUHN-NUMBER`, rejecting misplaced separators, before the CALL. `lib` is
unchanged, so other callers keep strict digits-only checking.

## Interfaces

None changed in `LUHN-REC`. The CLI output for a grouped number shows the
input as written.

## Risks

A separator rule that's too loose would accept `12--34`: TC-GRP-004.
