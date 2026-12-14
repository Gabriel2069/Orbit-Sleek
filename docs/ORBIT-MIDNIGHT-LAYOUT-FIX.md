# Orbit Sleek 1.33.13 · Click shell correction
Baseline e0f9f1813d2409aa41430cb1c368f692c58a96de (published 1.33.12). Reference: Oficina's frozen Click 1.5.2 SettingsView and OrbitMidnight, commit 26ee440.
- Replace NavigationSplitView with fixed floating HStack sidebar (190 pt, 14 pt inner padding, 12 pt outer inset, 22 pt radius) and one continuous backdrop; native window chrome retained.
- Canonical 27 pt module icons, 13 pt labels, 3 x 17 pt indicator, selected matchedGeometryEffect and 260 ms page timing. Existing last-tool restoration, all module IDs, keyboard shortcuts and deep links retained.
- Explicit viewport constraints on retained modules prevent hidden or wide content from controlling the shell's sizing; no destruction of visited views. Offset and opacity approximate Click transition while preserving in-flight scan state.
- Performance: adaptive native segmented/menu picker; separate wrapping confirmation note; flexible diagnostic details; bounded list surfaces. Root cause inferred from source, not reproduced on a physical Mac.
- Preserve per-domain semantic colors, actions, safety confirmations, update/signing pipeline, and finite sampling. No added tests or dependencies. Existing release gate unchanged. Physical layout check and compile/release still required.
