# Manual Test Checklist (EMU8086)

Run these tests after assembling `src/NEXUS_ARPA.asm` in EMU8086. Record actual results before describing the program as runtime-verified.

| Area | Test input / action | Expected behavior |
|---|---|---|
| Menu | Enter each option 1–5 | Correct menu action or exit |
| Numeric input | Empty line | Rejected; no value accepted |
| Numeric input | `12a` | Rejected after ENTER |
| Numeric input | `1234` | Rejected as more than three digits |
| Roll number | `0` or `1000` | Rejected |
| Roll number | `1` and `999` | Accepted if not already stored |
| Duplicate check | Add a record, then reuse its roll number | Duplicate warning; no second record stored |
| Name | Empty line | Rejected |
| Name | 11 letters | Stored |
| Name | More than 11 letters | First 11 stored; remaining characters discarded through ENTER |
| Marks / attendance | `0` and `100` | Accepted |
| Marks / attendance | `101` | Rejected |
| Zero display | Add a record with zero values where allowed, then view it | Zero values display as `0`, not blank |
| Calculation | Five subject marks `80, 70, 60, 50, 40` | Total `300`; average/percentage `60`; grade `C` |
| Risk logic | Attendance `80`, average `60` | Safe |
| Risk logic | Attendance `60`, average `45` | Warning |
| Risk logic | Attendance `40`, average `80` | Critical |
| Search | Search an existing roll number | Matching record displayed |
| Search | Search a non-existing roll number | Not-found message |
| Capacity | Add 20 valid records, then attempt a 21st | Storage-full message; existing records unchanged |
| Summary | Open risk analysis after adding test records | Safe + Warning + Critical equals stored record count |
| Exit | Select option 5 | Program exits |

**Note:** These are expected results derived from the source logic. They are not a claim that all tests have already passed on a live EMU8086 run.
