# Probe evaluator for actually.life INSTRUMENT v2.2 law.
# Executes the law of INSTRUMENT.md:23,27 (Layer 1) and :51-58 (five-rule precedence)
# in ONE forward pass: five checks -> base_valid -> sensitivity_positive -> instrument_valid -> reading.
# The pass itself is the acyclicity witness: every derived field is computed only from
# fields already computed. Fixture `reading` column = expected verdict; mismatch -> exit 1.
BEGIN { FS = "\t"; fails = 0 }

function finite(s) { return s ~ /^-?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$/ }

# ---------- pass 1: Layer-1 records ----------
FILENAME ~ /fix_instrument/ && /^#/ { next }
FILENAME ~ /fix_instrument/ && !ihdr { for (i=1;i<=NF;i++) IC[$i]=i; inf=NF; ihdr=1; next }
FILENAME ~ /fix_instrument/ {
  if (NF != inf) { printf "MALFORMED L1 row (%d cols, header %d): %s\n", NF, inf, $1; fails++; next }
  id = $(IC["instrument_id"])
  # five checks (INSTRUMENT.md:27) — inputs only, stored bits
  bv = 1; nchk = split("parser_ok raw_integrity control_streams resolution_measured provenance_ok", CHK, " ")
  for (i=1;i<=nchk;i++) { v = $(IC[CHK[i]]); if (v != "0" && v != "1") { bv = 0 } else { bv = bv && (v+0) } }
  # L1 numeric scan (rule-1 branch input; also guards the sens compare below)
  nln = split("input_floor_lo input_floor_hi output_resolution float_tol forced_lower forced_claim_threshold forced_N forced_N_min", LN, " ")
  l1num = ""
  for (i=1;i<=nln;i++) if (!finite($(IC[LN[i]]))) { l1num = LN[i]; break }
  # sensitivity (INSTRUMENT.md:23): base_valid + four forced_* Layer-1 fields, nothing else
  forcedbad = (!finite($(IC["forced_lower"])) || !finite($(IC["forced_claim_threshold"])) || !finite($(IC["forced_N"])) || !finite($(IC["forced_N_min"])))
  sens = 0
  if (bv && !forcedbad) sens = ($(IC["forced_lower"])+0 >= $(IC["forced_claim_threshold"])+0 && $(IC["forced_N"])+0 >= $(IC["forced_N_min"])+0)
  iv = (bv && sens) ? 1 : 0
  # consistency law (INSTRUMENT.md:27): stored instrument_valid must equal recomputed conjunction
  stored = $(IC["instrument_valid"])
  mism = (stored != "0" && stored != "1") || (stored+0 != iv)
  V[id] = mism ? 0 : iv; M[id] = mism; L1BAD[id] = l1num
  FLO[id] = $(IC["input_floor_lo"]); ORES[id] = $(IC["output_resolution"])
  printf "L1 %-3s base=%d sens=%d iv=%d stored=%s mismatch=%d l1_nonfinite=%s\n", id, bv, sens, iv, stored, mism, (l1num=="" ? "-" : l1num)
  next
}

# ---------- pass 2: readings, five-rule precedence (first match wins) ----------
FILENAME ~ /fix_readings/ && /^#/ { next }
FILENAME ~ /fix_readings/ && !rhdr { for (i=1;i<=NF;i++) RC[$i]=i; rnf=NF; rhdr=1; next }
FILENAME ~ /fix_readings/ {
  if (NF != rnf) { printf "MALFORMED L2 row (%d cols, header %d): %s\n", NF, rnf, $2; fails++; next }
  id = $(RC["instrument_id"]); ax = $(RC["axis"]); expect = $(RC["reading"])
  out = ""; why = ""
  # rule 1 — disjuncts are an OR (readings.tsv:7); executable order: iv, finite scan, N<N_min
  # (the N<N_min compare is only computable after N and N_min passed the finite scan)
  if (!(id in V))      { out = "unresolved"; why = "no Layer-1 record " id }
  else if (V[id] == 0) { out = "unresolved"; why = M[id] ? "rule1: stored instrument_valid != recomputed" : "rule1: instrument_valid=0" }
  if (out == "") {
    nrn = split("signal_magnitude effect lower upper interval_level N N_min claim_threshold", RN, " ")
    for (i=1;i<=nrn;i++) if (!finite($(RC[RN[i]]))) { out = "unresolved"; why = "rule1: row field " RN[i] " empty/non-finite"; break }
  }
  if (out == "" && L1BAD[id] != "") { out = "unresolved"; why = "rule1: Layer-1 field " L1BAD[id] " empty/non-finite" }
  if (out == "" && $(RC["N"])+0 < $(RC["N_min"])+0) { out = "unresolved"; why = "rule1: N<N_min" }
  # rule 2 — inputs (signal, floor_lo, ct, output_resolution) all proven finite above
  if (out == "" && ($(RC["signal_magnitude"])+0 <= FLO[id]+0 || $(RC["claim_threshold"])+0 < ORES[id]+0)) { out = "below_resolution"; why = "rule2" }
  # rules 3-5
  if (out == "" && $(RC["lower"])+0 >= $(RC["claim_threshold"])+0) { out = "detected"; why = "rule3" }
  if (out == "" && $(RC["upper"])+0 < $(RC["claim_threshold"])+0) { out = "contradicted"; why = "rule4" }
  if (out == "" && $(RC["lower"])+0 < $(RC["claim_threshold"])+0 && $(RC["claim_threshold"])+0 <= $(RC["upper"])+0) { out = "unresolved"; why = "rule5: straddle" }
  if (out == "") { out = "NO_RULE_MATCHED"; why = "hole" }
  ok = (out == expect); if (!ok) fails++
  printf "%-3s %-34s computed=%-16s expected=%-16s %-4s [%s]\n", id, ax, out, expect, (ok ? "PASS" : "FAIL"), why
}
END { print (fails ? "RESULT: " fails " FAIL" : "RESULT: all rows match expected"); exit (fails ? 1 : 0) }
