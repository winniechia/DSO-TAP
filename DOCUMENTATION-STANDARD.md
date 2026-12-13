# DSO-TAP Documentation Standard

Working standard based on the governance decisions discussed in this project. Historical documentation conventions, including independent documents and Excel alignment, require confirmation against the original source or an approved example. Do not treat this draft as proof that historical instructions were recovered.

## Required deliverables

- English-only competency README with numbered navigation to one independent Markdown document per original requirement.
- Independent documents use numbered filenames, e.g. `01-run-ansible-playbook.md`, `02-write-ansible-role.md`. Preserve full confirmed requirement wording in each heading.
- Each document includes Quick Navigation & Live Evidence, independent implementation evidence, How to Explain It to an Evaluator, and 30-Second Demo.
- Include technical explanation, hands-on steps, validation, lessons learned and limitations; use a third-grade analogy where applicable under the approved governance approach.
- Maintain a copy-ready Excel Competency Summary (Field / Content table and experience paragraph) for each requirement. Verify each entry against the requirement and evidence. An actual workbook is required only when explicitly requested; never claim workbook updates without inspecting it.
- Preserve REQUIREMENTS.md, TRACEABILITY.md and CHECKPOINT.md as governance records.

## Documentation Consistency Audit

Before merge, compare original requirement count, numbered independent document count, exact headings, README links, evidence links, evaluator explanation, demo and Excel-ready entries. Check that links resolve and distinguish live resources from historical evidence. Record limitations and cleanup status. Missing deliverables block completion. Do not fabricate evidence or expose restricted information.

Additional exact formatting conventions not recovered from the original source remain subject to user confirmation.

## Mandatory evaluator walkthrough

Each independent numbered competency document must include an `Evaluator Walkthrough` with five explicit subheadings in order: What, Why, How, Evidence, Limitations. Preserve existing required sections and distinguish observed evidence from unexecuted tests. G6 must verify all five subheadings and evidence alignment for every requirement before merge.
