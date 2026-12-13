# 48. Guided Build: Capstone Tuning Report

[Course index](../../../../README.md)

## Learning objective

Assemble an internally consistent final submission containing the schema, query suite, measured tuning report, integrity tests, decision record, and verified restore evidence.

## Materials

- [README.md](resources/01-README.md) — Start-here guide that points to the authoritative artifacts without duplicating their results.
- [manifest.txt](resources/02-manifest.txt) — Example complete relative-path inventory; adapt filenames to the actual tested files before running the checker.
- [tools/check_paths.py](resources/03-tools-check_paths.py) — Check manifest entries and local Markdown links without claiming to validate measurements or database behavior.
- [stages/03-indexes.md](resources/04-stages-03-indexes.md) — Example of a brief numbered-stage map that links to evidence rather than copying it.
- [report/tuning.md](resources/05-report-tuning.md) — Fill-in report structure that keeps claims tied to measured plans, result checks, and tradeoffs.
- [final-package-checklist](resources/06-final-package-checklist.txt) — Practical final assembly check without presenting a path check as proof of technical correctness.

## Check your understanding

You assembled every stage output into one coherent deliverable that explains what was built, how it was tested, and where its limits remain.

## Next lesson

Next, you will subject the complete submission to a reviewer-style reproduction challenge and correct any undocumented gap.

## Python source files

These copies remove the download wrapper from the supplied Python source. Syntax is checked; dependencies, fixtures and runtime behavior still require the lesson-specific checks. Read the resource instructions before running anything.

- [check_paths.py](practice/tools/check_paths.py)
