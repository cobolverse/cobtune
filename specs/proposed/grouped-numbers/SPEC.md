---
id: grouped-numbers
title: cardchk accepts numbers written in groups (spaces or dashes)
status: approved
owner: "@iladin"
approved_by: "@iladin"
interfaces: [cardchk]
---

# Grouped numbers

## Problem

People copy card numbers as they are printed: `4539 1488 0343 6467` or
`4539-1488-0343-6467`. cardchk calls those `ERROR not a number` today.

## Behaviour

In `cardchk` (not in LUHNCHK, which stays digits-only):

- A single space or a single dash between two digits is a separator and is
  removed before checking. `4539 1488 0343 6467` checks `4539148803436467`.
- Separators can be mixed (`4539-1488 0343-6467`).
- A separator at the start or end (after trimming), two separators in a row,
  or any other character is still `ERROR    not a number: <line>`.
- Output shows the number **as written** (trimmed): `VALID    4539 1488 0343 6467`.
  For `+`, the check digit is appended to the payload as written:
  `+ 7992 7398 71` gives `CHECK    7992 7398 713`.
- Length limits count digits only.

## Compatibility

`4539-1488-0343-6467` used to be an ERROR and is now VALID: this changes the
output of a stable interface, and was approved as a minor change because no
valid input changes its answer.

## Non-goals

Other separators (dots, slashes), grouping the output.
