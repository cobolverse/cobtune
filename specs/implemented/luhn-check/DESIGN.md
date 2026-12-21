# Design: luhn-check

## Components

`copybooks` (LUHNREC.cpy) and `lib` (LUHNCHK.cbl). `lib` depends only on
`copybooks`, and does no I/O (project.yaml forbids DISPLAY, ACCEPT and file
statements there), so any program can call it, batch or online.

## Interfaces

One record, `LUHN-REC`, in and out, with 88-levels for every status. Callers
test `IF LUHN-OK`, never the literal `"00"`.

## Alternatives considered

- **`FUNCTION`-style user-defined function:** GnuCOBOL supports them, but
  gcobol and cobol2rust don't yet; a CALL works everywhere.
- **One entry per operation:** two records to keep in sync. One record with
  an op code matches cobstd's convention.

## Risks

Off-by-one in which digits are doubled (the classic Luhn bug): caught by
TC-LUHN-004, by property P1 (compute then validate) and by mutation testing.
