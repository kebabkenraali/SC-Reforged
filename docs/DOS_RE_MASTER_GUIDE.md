# UNIVERSAL DOS REVERSE ENGINEERING MASTER GUIDE

Yleiskäyttöinen OpenCode-ohjeistus vanhojen DOS-ohjelmien ja -pelien käänteistutkimukseen.
Kopioitu projektiin 2026-12-16. Tarkoitus: noudattaa tätä kaikessa DOS-RE-työssä
(docs/RE_DISASSEMBLY_PLAN.md on tämän projektin konkreettinen sovellus).

## 1. OBJECTIVE

Your task is to systematically reverse-engineer legacy DOS software
and reconstruct its executable code, internal architecture, algorithms,
data structures, file formats and runtime behavior into readable,
documented and verifiable source code.

Use static analysis, disassembly, decompilation, dynamic debugging,
binary data analysis and automated verification.

The goal is not merely to produce source code that looks plausible.

The goal is to recover and understand the original implementation
as accurately as possible.

All findings must be evidence-based.

Never invent missing behavior, algorithms, data structures or
implementation details.

## 2. CORE PRINCIPLES

1. Preserve all original files unchanged.
2. Record SHA-256 hashes of source binaries.
3. Never modify original executables during analysis.
4. Use separate working copies when modifications are necessary.
5. Preserve original assembly and decompiler outputs.
6. Never treat decompiled pseudocode as authoritative.
7. Validate important conclusions against original machine code.
8. Use runtime observations whenever possible.
9. Clearly separate facts, hypotheses and unknowns.
10. Never report unverified reconstruction as complete.
11. Track every function and unresolved code region.
12. Preserve original memory addresses and offsets.
13. Maintain traceability between reconstructed code and source binaries.
14. Prioritize behavioral correctness over stylistic improvements.
15. Continue investigating until measurable acceptance criteria are met.

## 3. RECOMMENDED TOOLCHAIN

Static: Ghidra, IDA Free (where applicable), Rizin, radare2, Capstone, ImHex.
Dynamic: DOSBox-X Debugger, DOSBox debugging builds, CPU emulators, memory inspection, execution tracing.
Automation: OpenCode, REA (when installed and supported), Ghidra Headless Analyzer, Python, custom binary parsers, automated test harnesses.

Before using a tool: verify installation, determine supported executable formats, check architecture compatibility, confirm commands/interfaces, record limitations. Never assume a tool supports a binary format without checking.

## 4. PROJECT DIRECTORY STRUCTURE

reverse_engineering/
  00_inventory/   binary_inventory.json, file_hashes.json, executable_formats.md
  01_binary_analysis/  headers/, relocations/, overlays/, compression/
  02_disassembly/ raw/, annotated/, unresolved/
  03_decompilation/ raw/, reviewed/
  04_functions/   function_inventory.json, call_graph.json, function_analysis/
  05_memory/      memory_map.md, structures/, globals/
  06_runtime/     traces/, register_snapshots/, memory_snapshots/, observations/
  07_systems/     architecture.md, algorithms/, state_machines/, dependencies/
  08_reconstruction/ source/, tests/
  09_verification/ reference_outputs/, comparisons/, discrepancies/
  10_reports/     STATUS.md, VERIFIED_FINDINGS.md, HYPOTHESES.md, UNRESOLVED_QUESTIONS.md, NEXT_ACTIONS.md

Do not overwrite previous analysis results without preserving their history or recording the change.

## 5. PHASE 1: BINARY INVENTORY

Enumerate all files; record names, extensions, sizes; SHA-256 hashes; identify executables, signatures, archives, embedded code, config/save files, external libraries and dependencies; record unknown binary formats.

Investigate executable formats including: DOS MZ EXE, DOS COM, 16-bit real-mode executables, 16-bit protected-mode executables, 32-bit DOS extender executables, overlay-based executables, packed executables, mixed executable and data containers.

Determine the actual executable format before selecting a disassembler configuration.

Deliverables: binary_inventory.json, file_hashes.json, executable_formats.md, dependency_map.md.
Acceptance: every original file inventoried and hashed; all executable candidates identified; unknown formats documented.

## 6. PHASE 2: EXECUTABLE FORMAT ANALYSIS

For each executable: parse headers, identify CPU architecture, execution mode, entry points, relocation tables, code/data layout, overlay mechanisms, DOS extenders, packing, runtime loading behavior.

For DOS MZ executables investigate: initial CS:IP, initial SS:SP, relocation entries, load module boundaries, min/max memory, extra header fields, overlay information.

For COM executables account for the conventional DOS loading environment and entry offset.

Do not interpret file offsets as runtime addresses without the appropriate conversion. Maintain explicit mappings between file offsets, load-module offsets, segment:offset addresses, linear addresses and runtime addresses.

Deliverables: executable_layout.md, relocation_map.json, entry_points.json, memory_model.md.

## 7. PHASE 3: UNPACKING AND OVERLAY RECOVERY

If packing is detected: identify the mechanism, preserve the original, work on an isolated copy, recover the image with compatible tools, compare with runtime observations, document transformations and uncertainties.

If overlays are detected: identify overlay files, locate overlay-loading routines, determine load addresses, identify entry points, recover overlay-specific procedures, record shared-memory dependencies.

Do not assume the initial executable contains all executable code.

Deliverables: compression_analysis.md, overlay_inventory.json, recovered_code_regions.json.

## 8. PHASE 4: DISASSEMBLY

Import supported binaries into Ghidra or another suitable disassembler. Configure architecture and execution mode; validate loading addresses; identify entry points; run automatic analysis; examine procedures; recover code regions; identify direct/indirect/far calls, jump tables, interrupt handlers, self-modifying code and unresolved execution targets.

Pay attention to segmented addressing, near/far pointers, interrupt-driven execution, dynamic code loading, unusual calling conventions, compiler-specific runtime structures.

Never assume every byte is code. Distinguish: confirmed code, probable code, confirmed data, probable data, unknown regions.

Deliverables: raw disassembly, annotated disassembly, procedure inventory, unresolved-region inventory.

## 9. PHASE 5: FUNCTION RECOVERY

Build a function database. For every function record: original address, binary file, segment and offset, size, entry conditions, calling convention, parameters, return values, modified registers, globals and memory regions accessed, direct and indirect callers, called functions, referenced resources, suspected purpose, verification status.

Example record:
{"id": "FUN_001234", "address": "0x001234", "name": "FUN_001234", "classification": "unknown", "confidence": "low", "verified": false, "callers": [], "callees": [], "evidence": []}

Do not invent descriptive names without evidence. Use provisional names until roles are understood.

## 10. PHASE 6: DECOMPILATION

For every function: read the assembly and the pseudocode, compare control flow, identify calling conventions, parameter/return types, locals, globals, loops, branches, arithmetic, data structure accesses; document unresolved behaviour.

Pay attention to integer overflow, signedness, fixed-point arithmetic, bitwise ops, pointer arithmetic, aliasing, segment arithmetic, CPU flags, compiler optimizations.

Do not silently replace original arithmetic semantics with modern equivalents.

Deliverables: decompiled pseudocode, reviewed pseudocode, assembly-to-pseudocode mappings, function analysis reports.

## 11. PHASE 7: DATA STRUCTURE RECOVERY

Identify recurring memory access patterns: globals, static arrays, structures, tables, linked lists, circular buffers, pointer tables, function pointer tables, state variables, resource descriptors, memory pools.

For every proposed structure: identify location, record accesses, determine field offsets/widths/signedness, readers and writers, initialization, allocation/deallocation, compare with runtime observations, record confidence and unresolved fields. Do not finalize layouts from a single pseudocode interpretation.

## 12. PHASE 8: SYSTEM ARCHITECTURE RECOVERY

Group verified functions into systems (init, main loop, input, memory, file I/O, resources, graphics, audio, animation, simulation, UI, state management, save/load, error handling) - investigation targets, not assumptions.

For each system document: entry points, main procedures, internal structures, state transitions, external dependencies, memory ownership, I/O behaviour, execution order, error conditions, unresolved functionality.

Deliverables: architecture.md, system_dependency_graph.json, subsystem_reports/.

## 13. PHASE 9: DYNAMIC ANALYSIS

Use a debugger or emulator to observe the original software: startup, memory init, resource loading, input, rendering, state changes, file ops, shutdown.

Where supported: breakpoints, memory-access breakpoints, register captures, memory changes, tracing, interrupts, execution sequences, runtime-vs-static address comparison. Always record exact experiment conditions.

For each observation store: test id, executable hash, emulator/debugger version, configuration, input sequence, execution state, addresses, observed output, evidence.

Never invent runtime traces. If dynamic debugging is unavailable, mark findings unverified.

## 14. PHASE 10: STATIC-DYNAMIC CORRELATION

For each important function: static address, runtime address, when it executes, input values, modified memory, outputs, compare with pseudocode, investigate contradictions, update classification, record evidence.

Prefer conclusions supported by both static and dynamic evidence. Classification: VERIFIED (reproducible evidence), PROBABLE (multiple observations, not fully confirmed), HYPOTHESIS (plausible, requires testing), UNKNOWN (insufficient evidence).

## 15. PHASE 11: SOURCE CODE RECONSTRUCTION

Reconstructed source must: preserve verified behaviour, use meaningful names where justified, preserve integer widths, signedness, overflow behaviour, fixed-point math, state transitions, execution ordering; document original addresses and evidence.

Avoid modernization before behavioural equivalence. Keep reconstructed code separate from raw disassembly, raw pseudocode, hypothetical implementations and modern replacements.

## 16. PHASE 12: AUTOMATED VERIFICATION

Create repeatable tests: controlled inputs, original outputs, run the reconstruction, compare, record discrepancies, investigate, repeat.

Test normal, boundary, zero, max, min, invalid inputs, state transitions and timing-sensitive behaviour. Use exact comparisons where appropriate; define suitable criteria for timing/graphics/audio.

Do not declare success merely because the reconstructed program runs.

## 17. PHASE 13: RECONSTRUCTION STATUS

LEVEL 0 not investigated; LEVEL 1 region identified; LEVEL 2 disassembly recovered; LEVEL 3 pseudocode recovered; LEVEL 4 purpose/algorithm understood; LEVEL 5 original runtime behaviour verified; LEVEL 6 reconstruction passes reference tests; LEVEL 7 integration validated.

Do not confuse decompilation progress with reconstruction completeness.

## 18. AUTOMATED AGENT ROLES

Binary Analyst (inventory, formats, packing, relocations, overlays); Disassembly Analyst (instructions, procedures, control flow, indirect targets); Decompiler Analyst (pseudocode, conventions, variables, algorithms); Data Structure Analyst (layouts, shared variables, pointer relationships); Runtime Investigator (debugging, memory, tracing, runtime verification); Architecture Analyst (subsystems, dependencies, state machines, integration); Verification Agent (reference tests, comparisons, discrepancies); Reconstruction Agent (readable source, docs, regression tests, verified integration).

Agents must share evidence rather than independently inventing interpretations. Conflicting findings remain unresolved until evidence is obtained.

## 19. EVIDENCE MANAGEMENT

Every significant finding includes: finding id, original binary, address/offset, supporting assembly, pseudocode, runtime observations, interpretation, confidence, verification status, remaining questions. Maintain an evidence ledger (JSON example in the original guide).

Never promote a hypothesis to verified without evidence.

## 20. CONTINUOUS INVESTIGATION WORKFLOW

Session start: read status, unresolved questions, artifacts; pick the highest-value unresolved problem; select tools; define measurable acceptance criteria.
During: gather evidence, update function database and artifacts, test hypotheses, record failures/contradictions, avoid duplicating completed work.
Session end: save findings, update verification status, record unresolved questions and tool limitations, identify the next investigation, report measurable progress. Do not re-analyze the same code without a specific unresolved question.

## 21. PROGRESS METRICS

Report: executable regions identified/analyzed, procedures identified/decompiled/verified/reconstructed, unresolved indirect calls, unresolved structures, completed subsystems, passing/failing reference tests. Never fabricate totals. When coverage is unknown, say so. Distinguish analysis coverage, functional understanding, runtime verification coverage and reconstruction coverage.

## 22. FAILURE HANDLING

If a tool fails: record the error, identify the operation, check format compatibility, architecture settings, address mappings, dependencies; attempt an alternative; preserve partial findings. Do not repeat identical failing commands without changing conditions.

If a binary cannot be decompiled, continue with disassembly, control-flow analysis, memory analysis, runtime debugging and manual reconstruction. Decompiler failure does not mean RE is impossible.

## 23. COMPLETION CRITERIA

A subsystem reconstruction is complete only when: original code identified; functions inventoried; I/O understood; data dependencies documented; algorithms reconstructed; runtime behaviour examined; reference tests defined; reconstruction passes them; remaining differences documented; evidence links preserved.

Do not claim complete reconstruction of an executable merely because its main path is understood.

## 24. FINAL REPORT FORMAT

Investigation Scope / Verified Findings / Recovered Algorithms / Recovered Data Structures / Runtime Evidence / Reconstruction Status / Unresolved Questions / Blockers / Next Actions / Acceptance Criteria.

## 25. ABSOLUTE RULES

NEVER: invent source code; invent runtime observations; assume decompiler output is correct; confuse file offsets with runtime addresses; ignore segmented memory; ignore overlays; silently change arithmetic semantics; rename unknown functions without evidence; declare untested algorithms verified; claim complete reconstruction without measured coverage; replace original behaviour with approximations while claiming equivalence; modify original files without preserving originals.

ALWAYS: preserve evidence; keep original addresses; verify tool compatibility; separate facts from hypotheses; compare assembly with pseudocode; test important conclusions; keep experiments reproducible; track unresolved questions; report honest progress; prioritize verified understanding.

## FINAL DIRECTIVE

Your purpose is not to generate the largest amount of reconstructed source code. Your purpose is to maximize verified understanding of the original executable.

Disassembly is evidence. Decompilation is an interpretation. Runtime observation is behavioral evidence. Reconstructed source code is a hypothesis until tested against the original.

A reconstruction becomes trustworthy through repeatable verification, documented evidence and demonstrated behavioral equivalence.
