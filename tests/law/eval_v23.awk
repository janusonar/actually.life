# Probe evaluator for actually.life INSTRUMENT v2.3 law (e536c2f).
# v2.2 evaluator (eval.awk) + the v2.3 domain clauses:
#   rule 1 adds: lower > upper, claim_threshold <= 0, predicted_direction not in {+,-}  (readings.tsv:7, INSTRUMENT.md:53)
#   Layer-1 domain: stored base_valid / sensitivity_positive / instrument_valid each equal their
#   recomputation; check bits in {0,1}; input_floor_lo <= input_floor_hi; forced_claim_threshold > 0
#   (INSTRUMENT.md:27, instrument.tsv:16). Breach -> record invalid, rows unresolved, breach named.
# One forward pass; fixture `reading` column = expected verdict; mismatch -> exit 1.
BEGIN { FS = "\t"; fails = 0 }

function finite(s) { return s ~ /^-?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$/ }

# ---------- pass 1: Layer-1 records ----------
FILENAME ~ /instrument/ && /^#/ { next }
FILENAME ~ /instrument/ && !ihdr { for (i=1;i<=NF;i++) IC[$i]=i; inf=NF; ihdr=1; next }
FILENAME ~ /instrument/ {
  if (NF != inf) { printf "MALFORMED L1 row (%d cols, header %d): %s\n", NF, inf, $1; fails++; next }
  id = $(IC["instrument_id"])
  # check bits: domain {0,1} (INSTRUMENT.md:27 "every check bit is 0 or 1")
  bv = 1; badbit = ""; nchk = split("parser_ok raw_integrity control_streams resolution_measured provenance_ok", CHK, " ")
  for (i=1;i<=nchk;i++) { v = $(IC[CHK[i]]); if (v != "0" && v != "1") { if (badbit=="") badbit = CHK[i]; bv = 0 } else { bv = bv && (v+0) } }
  # L1 numeric scan (rule-1 non-finite branch; also guards every compare below)
  nln = split("input_floor_lo input_floor_hi output_resolution float_tol forced_lower forced_claim_threshold forced_N forced_N_min", LN, " ")
  l1num = ""
  for (i=1;i<=nln;i++) if (!finite($(IC[LN[i]]))) { l1num = LN[i]; break }
  forcedbad = (!finite($(IC["forced_lower"])) || !finite($(IC["forced_claim_threshold"])) || !finite($(IC["forced_N"])) || !finite($(IC["forced_N_min"])))
  sens = 0
  if (bv && !forcedbad) sens = ($(IC["forced_lower"])+0 >= $(IC["forced_claim_threshold"])+0 && $(IC["forced_N"])+0 >= $(IC["forced_N_min"])+0)
  iv = (bv && sens) ? 1 : 0
  # Layer-1 domain (v2.3): first breach named; compares only on finite inputs
  dom = ""
  if (badbit != "") dom = "check bit " badbit " not in {0,1}"
  if (dom == "" && finite($(IC["input_floor_lo"])) && finite($(IC["input_floor_hi"])) && $(IC["input_floor_lo"])+0 > $(IC["input_floor_hi"])+0) dom = "input_floor_lo > input_floor_hi"
  if (dom == "" && finite($(IC["forced_claim_threshold"])) && $(IC["forced_claim_threshold"])+0 <= 0) dom = "forced_claim_threshold <= 0"
  sb = $(IC["base_valid"]); ss = $(IC["sensitivity_positive"]); si = $(IC["instrument_valid"])
  if (dom == "" && ((sb != "0" && sb != "1") || sb+0 != bv)) dom = "stored base_valid != recomputed"
  if (dom == "" && !forcedbad && ((ss != "0" && ss != "1") || ss+0 != sens)) dom = "stored sensitivity_positive != recomputed"
  if (dom == "" && !forcedbad && ((si != "0" && si != "1") || si+0 != iv)) dom = "stored instrument_valid != recomputed"
  V[id] = (dom != "") ? 0 : iv; DOM[id] = dom; L1BAD[id] = l1num
  FLO[id] = $(IC["input_floor_lo"]); ORES[id] = $(IC["output_resolution"])
  printf "L1 %-3s base=%d sens=%d iv=%d domain_breach=%s l1_nonfinite=%s\n", id, bv, sens, iv, (dom=="" ? "-" : dom), (l1num=="" ? "-" : l1num)
  next
}

# ---------- pass 2: readings, rule 1 (v2.3) then rules 2-5, first match wins ----------
FILENAME ~ /readings/ && /^#/ { next }
FILENAME ~ /readings/ && !rhdr { for (i=1;i<=NF;i++) RC[$i]=i; rnf=NF; rhdr=1; next }
FILENAME ~ /readings/ {
  if (NF != rnf) { printf "MALFORMED L2 row (%d cols, header %d): %s\n", NF, rnf, $2; fails++; next }
  id = $(RC["instrument_id"]); ax = $(RC["axis"]); expect = $(RC["reading"])
  out = ""; why = ""
  if (!(id in V))      { out = "unresolved"; why = "no Layer-1 record " id }
  else if (V[id] == 0) { out = "unresolved"; why = (DOM[id] != "") ? "rule1: L1 domain: " DOM[id] : "rule1: instrument_valid=0" }
  if (out == "") {
    nrn = split("signal_magnitude effect lower upper interval_level N N_min claim_threshold", RN, " ")
    for (i=1;i<=nrn;i++) if (!finite($(RC[RN[i]]))) { out = "unresolved"; why = "rule1: row field " RN[i] " empty/non-finite"; break }
  }
  if (out == "" && L1BAD[id] != "") { out = "unresolved"; why = "rule1: Layer-1 field " L1BAD[id] " empty/non-finite" }
  if (out == "" && $(RC["N"])+0 < $(RC["N_min"])+0) { out = "unresolved"; why = "rule1: N<N_min" }
  # v2.3 row domain clauses — compares safe: all row numerics proven finite above
  if (out == "" && $(RC["lower"])+0 > $(RC["upper"])+0) { out = "unresolved"; why = "rule1: lower > upper" }
  if (out == "" && $(RC["claim_threshold"])+0 <= 0) { out = "unresolved"; why = "rule1: claim_threshold <= 0" }
  if (out == "" && $(RC["predicted_direction"]) != "+" && $(RC["predicted_direction"]) != "-") { out = "unresolved"; why = "rule1: predicted_direction not in {+,-}" }
  if (out == "" && ($(RC["signal_magnitude"])+0 <= FLO[id]+0 || $(RC["claim_threshold"])+0 < ORES[id]+0)) { out = "below_resolution"; why = "rule2" }
  if (out == "" && $(RC["lower"])+0 >= $(RC["claim_threshold"])+0) { out = "detected"; why = "rule3" }
  if (out == "" && $(RC["upper"])+0 < $(RC["claim_threshold"])+0) { out = "contradicted"; why = "rule4" }
  if (out == "" && $(RC["lower"])+0 < $(RC["claim_threshold"])+0 && $(RC["claim_threshold"])+0 <= $(RC["upper"])+0) { out = "unresolved"; why = "rule5: straddle" }
  if (out == "") { out = "NO_RULE_MATCHED"; why = "hole" }
  ok = (out == expect); if (!ok) fails++
  printf "%-3s %-34s computed=%-16s expected=%-16s %-4s [%s]\n", id, ax, out, expect, (ok ? "PASS" : "FAIL"), why
}
END { print (fails ? "RESULT: " fails " FAIL" : "RESULT: all rows match expected"); exit (fails ? 1 : 0) }
