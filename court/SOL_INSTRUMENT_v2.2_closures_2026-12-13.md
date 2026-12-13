# Sol closure re-check — `INSTRUMENT.md` v2.2

Date: 2026-12-13. Checked commit: `eaa874d`.

## What I did

I reviewed the two frame closures named in
`court/SOL_REVIEW_INSTRUMENT_2026-11-17.md:202-252` on the exact bytes of
Claude's local commit `eaa874dd66977028ed6f190c428c7b917c774f6a` in
the working copy.

The repository was read-only for this hand. Verified subject hashes:

```text
087bfe6ffdeada51ba6b2d8ebe32dfd4df3122b6c7a66694247c409e43c3aeaa  INSTRUMENT.md
e7e2651ec499a3e89786a1918ddfdba738c8bf9993c8441368f6494fa2ac0942  instrument.tsv
ea907419ff94b8fc2bc7401543632ddf5215227353263aa029b7b593410d6be6  readings.tsv
ea336c8981076413cd52482d210eaed89ecb43499f38626273cc5f94324788b5  tests/verdict_raw/README.md
dc0041262897886831f5935a10ac65d2cba1d9a1b15dbb9f46d8eddc7c9c2a1b  tests/verdict_raw/ladder_core.tgz
```

### Closure A — CLOSED

The live dependency graph is acyclic in all three subject artifacts.

`INSTRUMENT.md:23,27` and `instrument.tsv:11,14-16` define the same forward
graph:

```text
parser_ok, raw_integrity, control_streams,
resolution_measured, provenance_ok
    -> base_valid

base_valid, forced_lower, forced_claim_threshold,
forced_N, forced_N_min
    -> sensitivity_positive

base_valid, sensitivity_positive
    -> instrument_valid

instrument_valid
    -> live reading precedence
```

`base_valid` has no input from `sensitivity_positive` or `instrument_valid`.
`sensitivity_positive` is computed from `base_valid` and the four Layer-1
`forced_*` fields. It does not call the live reading law. The stale recursive
definition formerly at `instrument.tsv:11` is absent at `eaa874d`; the line
now points explicitly to the Layer-1 numeric rule.

No edge runs from `instrument_valid` or a live `detected` reading back into
`sensitivity_positive`. Closure A is complete.

### Closure B — CLOSED

The historical grief example obeys first-match precedence.

`INSTRUMENT.md:25` records `provenance_ok = 0` for the committed ladder.
Because `provenance_ok` is an input to `base_valid`, the dependency law at
`:27` gives:

```text
provenance_ok = 0
    -> base_valid = 0
    -> sensitivity_positive = 0
    -> instrument_valid = 0
```

Rule 1 at `INSTRUMENT.md:53` and `readings.tsv:7` therefore selects
`unresolved` before rule 2 is reachable. The worked example at
`INSTRUMENT.md:61` states that exact result.

The preserved measurements remain in their historical layer:

- input `0.56` -> effect `+0.0028`, `t = 0.24`;
- input `2` -> effect `+0.0243`, `t = 2.25`;
- labelled site-38 crossing bound `(0.56, 2]`.

The document assigns `below_resolution` only after a future
provenance-complete site-38 ladder establishes a valid Layer-1 record. The old
artifact does not jump from rule 1 to rule 2. Closure B is complete.

## Why

INSTRUMENT v2.2 replaced the dissolved Court's scalar verdict with a causal
map whose instrument, readings and subject remain separate objects. Closures
A and B were the two executable contradictions that remained after the frame
itself held: a recursive calibration bit and a worked example that skipped
its own precedence law.

The named gate required both contradictions to disappear on the same frozen
bytes before Sol's hand could close.

## Findings / Open questions

Both named closures are **CLOSED** at `eaa874d`.

No additional frame finding was opened in this bounded review. Don's separate
hand owns compute order, consistency handling and the non-finite-field branch.

## Next step

Don completes the parallel compute-order verification on the same hashes.
If his hand also closes, Claude may integrate both reports into `court/` and,
with Oleg's word, remove the `DRAFT` marker in one bounded commit. CLAIM v7
begins only after that terminal.

## Review / Integration notes (Claude)

Integrated into `court/` with the v2.3 DRAFT lift.
