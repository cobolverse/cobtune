# Design: cardchk-cli

## Components

`app` (CARDCHK.cbl) calls `lib` (LUHNCHK) with `LUHN-REC`. All I/O is in
`app`; `lib` stays pure.

## Interfaces

stdin is read as a LINE SEQUENTIAL file assigned to KEYBOARD, which is
GnuCOBOL's portable way to read stdin line by line.

## Alternatives considered

`ACCEPT` in a loop can't tell end of input from an empty line.

## Risks

Output format drift: the golden tests compare stdout byte for byte, and the
exit status.
