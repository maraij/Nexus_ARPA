# NEXUS ARPA

**Academic Risk & Performance Analyzer** is a menu-driven, 16-bit 8086 Assembly academic project for the EMU8086 environment. It demonstrates low-level input/output, parallel-array data storage, arithmetic, comparisons, procedure calls, macros, and DOS/BIOS interrupts.

## Repository structure

```text
NEXUS-ARPA/
├── README.md
├── .gitignore
├── src/
│   └── NEXUS_ARPA.asm
├── docs/
│   └── NEXUS_ARPA_Project_Report.docx
├── presentation/
│   └── NEXUS_ARPA_Project_Presentation.pptx
└── TESTING.md
```

## Features

- Add up to 20 student records in memory.
- Store a roll number, name, attendance percentage, and marks in five subjects.
- Calculate total marks and a whole-number average/percentage using integer division.
- Assign grades: A (80+), B (70–79), C (60–69), D (50–59), F (below 50).
- Classify academic risk using attendance and average thresholds:
  - **Critical:** attendance below 50% OR academic percentage below 30%.
  - **Warning:** not Critical, and attendance below 75% OR academic percentage below 50%.
  - **Safe:** attendance at least 75% AND academic percentage at least 50%.
- View all records, search by roll number, and view aggregate risk counts.

## Input rules

- Roll number: 1–999; duplicate roll numbers are rejected.
- Attendance and each subject mark: 0–100.
- Numeric input: one to three digits, followed by ENTER. Empty, non-numeric, and over-three-digit lines are rejected.
- Student name: at least one permitted letter/space; up to 11 characters are stored. Extra characters on the same line are consumed and discarded.

## Run in EMU8086

1. Open `src/NEXUS_ARPA.asm` in EMU8086.
2. Assemble/compile the source in EMU8086.
3. If assembly succeeds, run it in the emulator.
4. Follow the test cases in [`TESTING.md`](TESTING.md).

The source uses MASM-style 8086 syntax, DOS interrupt `21H`, and BIOS interrupt `10H`. The package contains source code, not a prebuilt `.EXE`. Compatibility with other assemblers/emulators is not guaranteed.

## Important limitations

- Records are stored in RAM only and are lost when the program exits.
- Maximum capacity is 20 records.
- Names are limited to 11 stored characters and accept letters and spaces.
- Percentage is calculated with integer division, so fractional remainders are truncated.
- Risk thresholds are fixed in the source code.
- No edit, delete, file export, or persistent database feature is included.

## Verification status

The source has received static review and was packaged with the corrections described in the report. It has **not been independently assembled or executed in EMU8086 as part of this packaging task**. Please complete the manual test checklist before claiming verified runtime behavior.

## Project authorship

Prepared by Maraij Babar and Kashaf Fatima for the Computer Organization and Assembly Language (COAL) course, Riphah International University, Sahiwal Campus. Student IDs are omitted from this public-facing copy.
