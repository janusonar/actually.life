# Don domain-law check — `INSTRUMENT.md` v2.3

Date: 2026-12-13. Checked commit: `e536c2f`.

## Subject bytes (verified this session, this Mac)

```text
HEAD  e536c2f45bd79e0f47c2f2ea44f95ebea4ce5cd4   (parent eaa874d; git log; tree clean, 0 modified)
20674304074fe5d6c288589ad692b5d486ef5299aa409270e1e72fd97475d5fd  INSTRUMENT.md
bab3b7e0b025c635519839aa10c8143080878ebe8eb03af02520fec7029ec2a8  instrument.tsv
9358514e94cf2e3170a1232a63ce1c7def4dd23439893dd76d272ce12279a321  readings.tsv
```

All three sha256 match the declared subject. `git diff eaa874d e536c2f` read in full:
3 files, 5 insertions / 5 deletions — the rule-1 line (INSTRUMENT.md + readings.tsv
comment), the Layer-1 domain sentence (INSTRUMENT.md + instrument.tsv comment),
the v2.3 header. Nothing else. My probe is independent of the builder's
(`claude_probe_v23` not read beyond its path).

## Verdicts

1. **Every v2.3 clause decidable from TSV fields alone, fires on its case,
   no compare before its inputs are proven finite — closed.**
2. **No v2.2 verdict changes except the `lower > upper` row — closed.**
3. **Rules 2–5 total over rows surviving rule 1 — closed.**
4. **No clause exceeds a domain the v2.2 text already declared — closed**,
   with the two weakest carriers named below.

## 1. The clauses, each firing named (P3, 23/23, exit 0)

Row domain (readings.tsv:7, INSTRUMENT.md:53): `lower > upper`,
`claim_threshold <= 0`, `predicted_direction` = `x` — each `unresolved`,
breach named. Layer-1 domain (INSTRUMENT.md:27, instrument.tsv:16): stored
`base_valid` lie alone (I8), stored `sensitivity_positive` lie alone (I9),
`input_floor_lo > input_floor_hi` (I10), `forced_claim_threshold = 0` (I11 —
the case where a zero threshold certifies sensitivity for free),
check bit `= 2` (I12) — each record invalid, rows `unresolved`, breach named.
Every input is a column of the two TSVs. In the law's listed order the three
row clauses stand after the non-finite clause, so their compares only see
finite numbers; in Layer 1 the floor and forced compares run after the
non-finite scan (same single executable reordering as v2.2's `N < N_min`,
verdict-preserving: every route inside rule 1 and the L1 domain lands in
`unresolved`, only the named reason varies).

## 2. Verdict delta v2.2 → v2.3 (P1, P2)

P1: v2.2 evaluator on the 13 v2.2 fixture rows — 13/13, exit 0 (rerun this
session). P2: v2.3 evaluator on the same 13 rows with exactly one expectation
flipped (`OUTSIDE_GATE_lower_gt_upper`: `detected` → `unresolved`) — 13/13,
exit 0. So on the verified v2.2 set the diff changes exactly one verdict, the
named one. (I3's *reason* string moved from `stored instrument_valid !=
recomputed` to `L1 domain: stored base_valid != recomputed`; verdict
identical.)

## 3. Totality after rule 1 (P3)

Rows surviving rule 1 carry finite numerics, `lower <= upper`,
`claim_threshold > 0`. Then: `ct <= lower` → rule 3; `ct > upper` → rule 4;
`lower < ct <= upper` → rule 5 — a partition. Boundary rows:
`ct = lower` → `detected`, `ct = upper` → rule-5 `unresolved`,
`lower = upper` point interval with `ct` above → `contradicted`. The
evaluator's hole detector (`NO_RULE_MATCHED`) fired zero times across all
23 rows.

## 4. v2.2 declarations behind each clause

| clause | v2.2 carrier (at eaa874d) |
|---|---|
| check bits ∈ {0,1} | INSTRUMENT.md:18 "each a separate fact (`1` holds, `0` fails)" |
| `input_floor_lo <= input_floor_hi` | :14 "measured floor has `lo = hi`; a bounded one has `lo < hi`" |
| `predicted_direction ∈ {+,-}` | :31, :84 "Closed sets" |
| `claim_threshold > 0` | :31, :47 "(output scale, > 0)" |
| stored derived bits = recomputation | instrument.tsv:14-16 define all three as equations |
| `lower <= upper` | :42 "the interval bounds" — carried by the word *interval* (and rule 5's algebra), not by an explicit inequality |
| `forced_claim_threshold > 0` | :23 "the forced-signal row meets the `detected` numeric rule" + :47 row-threshold domain — carried by reading the forced row as a row |

The last two are declarations by reading, not by an explicit v2.2 inequality;
named here for Sol's frame read. Both are inside what the v2.2 text means by
its own words; neither clause invents a bound absent from it.

## Cross-measurement (P4)

The 23 v2.3 fixture rows under the v2.2 law: **7 FAIL** — six false
`detected` (`lower>upper`, `direction=x`, I8, I9, I10, I11) and one false
`below_resolution` (`claim_threshold = 0` slips through rule 2's
`ct < output_resolution`). The builder's 8-FAIL figure is on his own fixture
set; different sets, both measure the same hole class from different rows.

## Probe provenance

```text
tests/law/
66007fde6f8e0c71a70b98dd84d4f823fc522c66859c950523fd8ba8a8795790  eval_v23.awk
3912a61c8f67b6130cceaafbb0a910887d4704b3737179943a7ea751bd22390c  fix2_instrument.tsv
782f6cb5dacef939b1e2579d97aa56f1da94a120370deebc122f128dcb136c1f  fix2_readings.tsv
60531e9a20c70f2ac59f7a3c395998ffbf92c35ed7a05c970150d02e4de57ac0  fix_readings_delta.tsv
(v2.2 probe, unchanged: eval.awk 4d5a3e30…, fix_instrument.tsv a3f98277…, fix_readings.tsv e6a46bd1…)
P1: awk -f eval.awk     fix_instrument.tsv  fix_readings.tsv        -> exit 0 (13 PASS)
P2: awk -f eval_v23.awk fix_instrument.tsv  fix_readings_delta.tsv  -> exit 0 (13 PASS)
P3: awk -f eval_v23.awk fix2_instrument.tsv fix2_readings.tsv       -> exit 0 (23 PASS)
P4: awk -f eval.awk     cross copies of fix2                        -> exit 1 (7 FAIL, listed above)
```

Full P3 output:

```text
L1 I1  base=1 sens=1 iv=1 domain_breach=- l1_nonfinite=-
L1 I2  base=0 sens=0 iv=0 domain_breach=- l1_nonfinite=-
L1 I3  base=0 sens=0 iv=0 domain_breach=stored base_valid != recomputed l1_nonfinite=-
L1 I4  base=1 sens=1 iv=1 domain_breach=- l1_nonfinite=input_floor_lo
L1 I5  base=1 sens=1 iv=1 domain_breach=- l1_nonfinite=float_tol
L1 I7  base=1 sens=0 iv=0 domain_breach=- l1_nonfinite=forced_N
L1 I8  base=1 sens=1 iv=1 domain_breach=stored base_valid != recomputed l1_nonfinite=-
L1 I9  base=1 sens=1 iv=1 domain_breach=stored sensitivity_positive != recomputed l1_nonfinite=-
L1 I10 base=1 sens=1 iv=1 domain_breach=input_floor_lo > input_floor_hi l1_nonfinite=-
L1 I11 base=1 sens=1 iv=1 domain_breach=forced_claim_threshold <= 0 l1_nonfinite=-
L1 I12 base=0 sens=0 iv=0 domain_breach=check bit parser_ok not in {0,1} l1_nonfinite=-
I1  happy_detected_rule3               computed=detected         expected=detected         PASS [rule3]
I1  branch1_row_effect_empty           computed=unresolved       expected=unresolved       PASS [rule1: row field effect empty/non-finite]
I4  branch1_L1_floor_lo_NaN            computed=unresolved       expected=unresolved       PASS [rule1: Layer-1 field input_floor_lo empty/non-finite]
I5  branch1_L1_float_tol_empty         computed=unresolved       expected=unresolved       PASS [rule1: Layer-1 field float_tol empty/non-finite]
I3  branch2_stored_ne_recomputed       computed=unresolved       expected=unresolved       PASS [rule1: L1 domain: stored base_valid != recomputed]
I2  rule1_honest_iv_zero               computed=unresolved       expected=unresolved       PASS [rule1: instrument_valid=0]
I1  rule2_beats_rule3_input_floor      computed=below_resolution expected=below_resolution PASS [rule2]
I1  rule2_beats_rule3_ct_below_res     computed=below_resolution expected=below_resolution PASS [rule2]
I1  rule1_N_lt_Nmin_beats_rule3        computed=unresolved       expected=unresolved       PASS [rule1: N<N_min]
I1  rule5_straddle                     computed=unresolved       expected=unresolved       PASS [rule5: straddle]
I1  rule4_contradicted                 computed=contradicted     expected=contradicted     PASS [rule4]
I7  double_route_forced_N_empty        computed=unresolved       expected=unresolved       PASS [rule1: instrument_valid=0]
I1  domain_lower_gt_upper              computed=unresolved       expected=unresolved       PASS [rule1: lower > upper]
I1  domain_ct_zero                     computed=unresolved       expected=unresolved       PASS [rule1: claim_threshold <= 0]
I1  domain_direction_x                 computed=unresolved       expected=unresolved       PASS [rule1: predicted_direction not in {+,-}]
I8  domain_L1_base_valid_lie           computed=unresolved       expected=unresolved       PASS [rule1: L1 domain: stored base_valid != recomputed]
I9  domain_L1_sensitivity_lie          computed=unresolved       expected=unresolved       PASS [rule1: L1 domain: stored sensitivity_positive != recomputed]
I10 domain_L1_floor_order              computed=unresolved       expected=unresolved       PASS [rule1: L1 domain: input_floor_lo > input_floor_hi]
I11 domain_L1_forced_ct_zero           computed=unresolved       expected=unresolved       PASS [rule1: L1 domain: forced_claim_threshold <= 0]
I12 domain_L1_check_bit_two            computed=unresolved       expected=unresolved       PASS [rule1: L1 domain: check bit parser_ok not in {0,1}]
I1  totality_ct_eq_lower               computed=detected         expected=detected         PASS [rule3]
I1  totality_ct_eq_upper               computed=unresolved       expected=unresolved       PASS [rule5: straddle]
I1  totality_point_interval            computed=contradicted     expected=contradicted     PASS [rule4]
RESULT: all rows match expected
```

## Outside this gate

Nothing new opened. The v2.2 report's two coordinates are the subject of this
diff and are closed by it. The probe set (evaluator + fixtures, hashes above)
is committed in `tests/law/`.
