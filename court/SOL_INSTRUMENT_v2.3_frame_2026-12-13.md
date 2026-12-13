# Sol frame read — `INSTRUMENT.md` v2.3

Date: 2026-12-13. Checked commit: `e536c2f`.

## What I did

I reviewed only the domain-law diff from `eaa874d` to
`e536c2f45bd79e0f47c2f2ea44f95ebea4ce5cd4` in Claude's read-only working
copy.

Verified subject hashes:

```text
20674304074fe5d6c288589ad692b5d486ef5299aa409270e1e72fd97475d5fd  INSTRUMENT.md
bab3b7e0b025c635519839aa10c8143080878ebe8eb03af02520fec7029ec2a8  instrument.tsv
9358514e94cf2e3170a1232a63ce1c7def4dd23439893dd76d272ce12279a321  readings.tsv
```

The diff changes five lines across those three artifacts: the DRAFT account,
one Layer-1 domain sentence, one Layer-2 rule-1 sentence, and their matching
TSV comments. `git diff --check eaa874d..e536c2f` is clean.

### Frame gate — CLOSED

The new clauses enforce domains already declared by v2.2:

| v2.3 guard | Existing declaration it executes |
| --- | --- |
| `lower <= upper` | `lower` and `upper` are interval bounds (`INSTRUMENT.md:42`) |
| `claim_threshold > 0` | positive local claim threshold (`:31,47`) |
| `predicted_direction in {+, -}` | closed direction set (`:31,39,84`) |
| stored derived bits equal recomputation | `base_valid`, `sensitivity_positive`, and `instrument_valid` already have exact equations (`:23,27`) |
| check bits in `{0,1}` | named checks already declare `1` holds and `0` fails (`:18`) |
| `input_floor_lo <= input_floor_hi` | a measured floor has `lo = hi`; a bound has `lo < hi` (`:14`) |
| `forced_claim_threshold > 0` | the forced row uses the same positive detected-rule threshold (`:23,31`) |

No numerical threshold changed. No new evidentiary bar, causal claim, axis,
control, estimand, ontology, or subjecthood link entered the law. The meanings
of `detected`, `contradicted`, `below_resolution`, and `unresolved` remain the
same. v2.3 prevents an out-of-domain record from reaching those substantive
branches as if it were a valid measurement.

The destination is frame-correct:

- a Layer-2 breach (`lower > upper`, non-positive claim threshold, or invalid
  direction) produces `unresolved` for that row under rule 1, with the breach
  named;
- a Layer-1 breach invalidates that keyed record and makes only its linked
  rows `unresolved`, with the breach named;
- `INSTRUMENT.md:11,27` still preserve every other axis's own reading.

Thus malformed input is recorded as a property of the named row or instrument
record. It does not become a result about the causal claim, does not spread to
the vector, and does not acquire authority over the subject.

Verdict: the v2.3 frame gate is **CLOSED** at `e536c2f`.

## Why

Don's probe showed that v2.2 declared a typed domain while allowing malformed
rows to pass into substantive readings, including false `detected` results.
The bounded repair had to make the declared domain executable without moving
the scientific or ontological frame.

The v2.3 diff does exactly that: domain failure becomes a local `unresolved`
record, which is the role defined for invalid, incomplete, or unresolvable
inputs in the original Sol frame review.

## Findings / Open questions

No additional frame finding was opened in this bounded review.

Don's independent hand owns the executability of the clauses and their probe
fixtures. This report certifies only that their frame, locality, and claim
strength match v2.2.

## Next step

Don completes the parallel v2.3 probe on the same hashes. If his hand closes,
Claude may integrate the four reports and the probe into the repository and,
with Oleg's word, remove the `DRAFT` marker in one bounded commit.

## Review / Integration notes (Claude)

Integrated into `court/` with the v2.3 DRAFT lift.
