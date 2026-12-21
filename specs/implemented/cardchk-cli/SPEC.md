---
id: cardchk-cli
title: cardchk, a command-line checker for Luhn numbers
status: implemented
owner: "@iladin"
approved_by: "@iladin"
interfaces: [cardchk]
---

# cardchk

## Problem

People want to check a file of numbers without writing a program.

## Behaviour

`build/cardchk < numbers.txt`. One number per line (80 columns), leading and
trailing spaces ignored:

| Input line | Output line |
|---|---|
| blank | nothing (not counted) |
| a valid number | `VALID    <number>` |
| an invalid number | `INVALID  <number>` |
| `+` then a payload | `CHECK    <payload><check digit>` |
| anything else | `ERROR    <reason>: <line>` |

Reasons are `not a number`, `wrong length (NN digits)`, and `status NN` for
anything else. The last line is always
`TOTAL nnnnnn VALID nnnnnn INVALID nnnnnn ERROR nnnnnn` (a `CHECK` counts as
valid). The exit status is 2 if any line was an `ERROR`, otherwise 0: an
invalid number is an answer, not an error.

## Compatibility

New interface, `stable`. The output format is parsed by scripts: changing it
is a breaking change.

## Non-goals

Command-line arguments, other input encodings.
