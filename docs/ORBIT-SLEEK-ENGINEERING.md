# Orbit Sleek | Functional engineering

Baseline: afc252e8d7eaf641d3ae9bc65e5b7660e8603ee2 (Mac Sai fork). Preserve upstream license and attribution. No visual redesign or release in this round.

## Foreground-only policy
- No antivirus scan in Smart Scan; malware navigation and database controls hidden. Legacy sources retained for upstream compatibility pending full dependency audit.
- No menu helper auto-start or watchdog; hide launch-at-login and menu controls. Close last window quits the app. Resource hogs collect two finite samples on entry/refresh instead of continuous polling. No forced removal of other apps' login items.
- Keep destructive actions explicit and preserve existing SafetyGuard and cleanup selection checks.

## Capability inventory (source present, NOT yet validated)
| Area | Existing implementation |
|---|---|
| Cleanup | System junk, mail attachments, trash, project junk, developer disk hogs, history |
| Applications | Uninstaller, unused apps, extensions, app updates, app permissions |
| Storage | Space Lens, large/old files, duplicates, shredder |
| Performance | Resource hogs, startup agents/daemons, maintenance, file associations |
| Privacy | Browser extensions, saved Wi-Fi, local privacy cleanup |

## Acceptance / remaining gaps
1. Build and test on macOS; verify close/quit and zero own resident processes using Activity Monitor after exit. Audit all async loops, login helper packaging and malware network paths; remove unreachable code in a separate reviewed change.
2. Before any installation or distribution, isolate bundle identifiers, shared defaults, logs and URL schemes from Mac Sai; remove upstream self-update endpoints, signing configuration and Homebrew assumptions. Do not ship with upstream identity or auto-update feed.
3. On-demand system health snapshot added to Optimization; shared collector moved into MacCleanKit. Battery health/cycles remain unavailable in the existing collector; implement and validate sensor support separately. Audit scanner coverage against Mole/PureMac; implement missing rules independently unless license compatibility is verified. No code imported from other projects yet.
4. Verify file identity, permissions, symlink handling, quarantine/trash/restore behavior and destructive operation confirmation in fixtures; no deletion test on personal data. Validate real functional parity against CleanMyMac excluding malware and resident monitoring.
5. Build visual identity only after functional gate. No release or DMG authorized by this change.
