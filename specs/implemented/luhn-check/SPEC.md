---
id: luhn-check
title: Luhn check digits as a callable subprogram
status: implemented
owner: "@iladin"
approved_by: "@iladin"
interfaces: [LUHNCHK]
---

# Luhn check digits

## Problem

Card numbers, IMEIs and many account numbers end in a Luhn (mod 10) check
digit, which catches every single-digit typo and almost every swap of two
adjacent digits. Programs need to check such numbers and to make new ones.

## Behaviour

`CALL "LUHNCHK" USING LUHN-REC` (`src/copy/LUHNREC.cpy`).

Inputs:

- `LUHN-OP`: `VALIDATE` (is this a valid number?) or `COMPUTE` (what check
  digit does this payload need?).
- `LUHN-NUMBER`: digits, left-justified, ended by the first space (32 columns).

The digits are summed right to left. Every second digit, starting with the
rightmost for `COMPUTE` and the one left of it for `VALIDATE`, is doubled,
and a doubled digit over 9 counts as itself minus 9. A number is valid when
the sum is a multiple of 10. The check digit is `(10 - sum mod 10) mod 10`.

Outputs, set on every call (nothing is left from an earlier call):

| `LUHN-STATUS` | 88-level | Meaning |
|---|---|---|
| `00` | `LUHN-OK` | valid (`VALIDATE`), or the check digit is in `LUHN-CHECK-DIGIT` (`COMPUTE`) |
| `10` | `LUHN-INVALID` | `VALIDATE` only: the checksum fails |
| `20` | `LUHN-BAD-CHAR` | a character before the first space isn't a digit, or anything but spaces follows it |
| `21` | `LUHN-BAD-LENGTH` | `VALIDATE` needs 2-19 digits, `COMPUTE` 1-18 (so the result fits in 19) |
| `90` | `LUHN-BAD-OP` | `LUHN-OP` is neither |

`LUHN-DIGITS` is the number of characters before the first space (0 for
`BAD-OP`). `LUHN-CHECK-DIGIT` is 0 unless `COMPUTE` succeeded.
`BAD-CHAR` takes precedence over `BAD-LENGTH`.

## Compatibility

New interface, `stable`.

## Non-goals

Spaces or dashes inside a number (see `specs/proposed/grouped-numbers`),
issuer (BIN) checks, other check-digit schemes.
