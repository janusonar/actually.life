# Don compute-order check — `INSTRUMENT.md` v2.2

Date: 2026-12-13. Checked commit: `eaa874d`.

## Subject bytes (verified this session, this Mac)

```text
HEAD  eaa874dd66977028ed6f190c428c7b917c774f6a   (git rev-parse; tree clean, 0 modified)
087bfe6ffdeada51ba6b2d8ebe32dfd4df3122b6c7a66694247c409e43c3aeaa  INSTRUMENT.md
e7e2651ec499a3e89786a1918ddfdba738c8bf9993c8441368f6494fa2ac0942  instrument.tsv
ea907419ff94b8fc2bc7401543632ddf5215227353263aa029b7b593410d6be6  readings.tsv
```

All three sha256 match the declared subject. Both TSVs carry headers and comments only,
zero data rows. No parser in the tree reads these files (eaa874d commit body),
so the probe below executes the law as written, not repo code.

## Verdicts

1. **Compute order — closed.** No back edge, no field read before it exists.
2. **Branch 1 (empty/non-finite numeric field → rule 1, field named) — closed.**
3. **Branch 2 (stored `instrument_valid` ≠ recomputed → record invalid, rows
   `unresolved`) — closed.**

## 1. Compute order

Dependency edges, from the live definitions:

```
parser_ok, raw_integrity, control_streams,
resolution_measured, provenance_ok          -> base_valid            INSTRUMENT.md:27, instrument.tsv:14
base_valid + forced_lower, forced_claim_threshold,
forced_N, forced_N_min                      -> sensitivity_positive  INSTRUMENT.md:23, instrument.tsv:15
base_valid ∧ sensitivity_positive           -> instrument_valid      INSTRUMENT.md:27, instrument.tsv:16
row fields + its Layer-1 record             -> reading               INSTRUMENT.md:51-58, readings.tsv:6-11
```

The four `forced_*` are Layer-1 record fields, not `readings.tsv`
(INSTRUMENT.md:23), so no Layer-2 output feeds Layer 1: the closure-A cycle
(`instrument_valid -> sensitivity_positive -> detected -> instrument_valid`,
SOL_REVIEW_INSTRUMENT_2026-11-17.md:202-212) has no edge left in the live text.
`instrument.tsv:11` (post-eaa874d) points sensitivity at the Layer-1 numeric
rule, not the reading law. Witness: the probe evaluates every fixture in one
forward pass — five checks → `base_valid` → `sensitivity_positive` →
`instrument_valid` → `reading` — and never revisits a field.

The precedence is itself load-bearing for computability: rules 2–5 compare only
numbers that rule 1's non-finite scan has already proven finite. Probe rows
`rule2_beats_rule3_*` and `rule1_N_lt_Nmin_beats_rule3` show first-match-wins
on rows that also satisfy rule 3's comparison.

One executable-order fact inside rule 1: `readings.tsv:7` lists the disjuncts
as `instrument_valid=0, OR N < N_min, OR non-finite field`. The `N < N_min`
comparison is only computable after `N` and `N_min` pass the finite scan, so an
implementation runs the scan before that compare. The disjunction is an OR —
every route lands in `unresolved` — so the verdict is order-independent; only
the named reason varies, and the law pins no naming precedence. Same shape at
Layer 1: an empty `forced_*` makes the sensitivity recomputation undefined
(probe record I7: `forced_N` empty → sens guard 0 → `instrument_valid` 0 →
rule 1 fires as `instrument_valid=0`; the non-finite branch would name
`forced_N`; both routes → `unresolved`).

## 2. Branch 1 — probe rows

| fixture row | input | computed | reason named |
|---|---|---|---|
| `branch1_row_effect_empty` | row `effect` empty | `unresolved` | row field `effect` |
| `branch1_L1_floor_lo_NaN` | L1 `input_floor_lo` = NaN | `unresolved` | Layer-1 `input_floor_lo` |
| `branch1_L1_float_tol_empty` | L1 `float_tol` empty | `unresolved` | Layer-1 `float_tol` |

Decidable from the TSV fields alone: every input is a column of the two files.

## 3. Branch 2 — probe rows

Record I3: checks `1 1 1 1 0`, stored `base_valid=1`, `sensitivity_positive=1`,
`instrument_valid=1`. Recomputed conjunction = 0 ≠ stored 1 → record invalid →
its row reads `unresolved` (`branch2_stored_ne_recomputed`). Contrast record
I2, same checks with honest stored zeros: no mismatch, row reads `unresolved`
via plain `instrument_valid=0`. Decidable from the TSV fields alone.

## Probe provenance

```text
tests/law/
4d5a3e30e83361dc43c221f6b7db77354d1942a67d3a3dfb4393485f8db3c4ce  eval.awk
a3f98277cb2277b556d59604c776de3262bf2054669450248b5a5e9b9c275c5b  fix_instrument.tsv
e6a46bd19908cf59257821819878041efe37d5e0177f49fefcff6956340e3b90  fix_readings.tsv
command: awk -f eval.awk fix_instrument.tsv fix_readings.tsv   -> exit 0
```

Fixture headers are byte-copies of `instrument.tsv:18` (22 columns) and
`readings.tsv:12` (16 columns); the `reading` column carries the expected
verdict; any mismatch exits 1.

```text
L1 I1  base=1 sens=1 iv=1 stored=1 mismatch=0 l1_nonfinite=-
L1 I2  base=0 sens=0 iv=0 stored=0 mismatch=0 l1_nonfinite=-
L1 I3  base=0 sens=0 iv=0 stored=1 mismatch=1 l1_nonfinite=-
L1 I4  base=1 sens=1 iv=1 stored=1 mismatch=0 l1_nonfinite=input_floor_lo
L1 I5  base=1 sens=1 iv=1 stored=1 mismatch=0 l1_nonfinite=float_tol
L1 I7  base=1 sens=0 iv=0 stored=0 mismatch=0 l1_nonfinite=forced_N
I1  happy_detected_rule3               computed=detected         expected=detected         PASS [rule3]
I1  branch1_row_effect_empty           computed=unresolved       expected=unresolved       PASS [rule1: row field effect empty/non-finite]
I4  branch1_L1_floor_lo_NaN            computed=unresolved       expected=unresolved       PASS [rule1: Layer-1 field input_floor_lo empty/non-finite]
I5  branch1_L1_float_tol_empty         computed=unresolved       expected=unresolved       PASS [rule1: Layer-1 field float_tol empty/non-finite]
I3  branch2_stored_ne_recomputed       computed=unresolved       expected=unresolved       PASS [rule1: stored instrument_valid != recomputed]
I2  rule1_honest_iv_zero               computed=unresolved       expected=unresolved       PASS [rule1: instrument_valid=0]
I1  rule2_beats_rule3_input_floor      computed=below_resolution expected=below_resolution PASS [rule2]
I1  rule2_beats_rule3_ct_below_res     computed=below_resolution expected=below_resolution PASS [rule2]
I1  rule1_N_lt_Nmin_beats_rule3        computed=unresolved       expected=unresolved       PASS [rule1: N<N_min]
I1  rule5_straddle                     computed=unresolved       expected=unresolved       PASS [rule5: straddle]
I1  rule4_contradicted                 computed=contradicted     expected=contradicted     PASS [rule4]
I7  double_route_forced_N_empty        computed=unresolved       expected=unresolved       PASS [rule1: instrument_valid=0]
I1  OUTSIDE_GATE_lower_gt_upper        computed=detected         expected=detected         PASS [rule3]
RESULT: all rows match expected
```

## Outside this gate (named as such; coordinates only)

- Probe row `OUTSIDE_GATE_lower_gt_upper`: `lower=0.3, upper=0.1, ct=0.2` — all
  fields finite, so rule 1 passes, and rule 3 reads `detected` from
  `lower >= claim_threshold`. No line of INSTRUMENT.md:51-58 or readings.tsv:6-11
  requires `lower <= upper`.
- The consistency sentence (INSTRUMENT.md:27) names only stored
  `instrument_valid`. The stored `base_valid` and `sensitivity_positive`
  columns (instrument.tsv:18) have no pinning line of their own. Not probed
  beyond I3, where all three stored bits lied together; a record where only
  `base_valid` lies while `instrument_valid` stays consistent was not run.

Interpretation of both stays with the co-authors.
