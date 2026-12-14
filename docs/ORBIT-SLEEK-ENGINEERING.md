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

## Second engineering pass
- Battery health uses only comparable raw capacity values and rejects implausible readings; cycle count is optional and validated. Apple Silicon runtime verification pending.
- Added aged, opt-in package/editor cache targets. No other repositories' source copied.
- Backups, document versions, Xcode artifacts, language resources, installers, incomplete downloads, mail attachments and Trash require opt-in at category level. Audit UI selection paths before release.
- Permanent cleanup rechecks item/parent identity immediately before removal, including after size traversal. This reduces but does not eliminate path API races.
- Block inherited Sparkle installation and automatic update checks; Settings links only to the fork's release page. Remaining identity/packaging/network surface must be isolated before distribution.
- Added policy regression tests; not yet executed on macOS.

- Initial selection now excludes duplicate URLs that appear in any opt-out category. Updated affected upstream test expectations for explicit selection and foreground-only settings; added duplicate-URL regression assertion.

## Third engineering pass
- All shared preselection routes now honor category opt-outs. Cleanup compares scan-time inode/device when available, in addition to pre-dispatch identity verification. No path API eliminates all races.
- Isolated app identifier, URL scheme, shared preferences, cache database and logs; DMG staging and filename are separate. Removed bundled login monitor and inherited update feed configuration from packaging. Legacy install/uninstall scripts fail closed rather than modifying Mac Sai.
- Upstream framework and source attribution retained. No signing identity or paid service provisioned. CI and macOS runtime tests remain required; no claim of functional parity or production readiness.

## Distribution gate
- Replaced upstream release workflow with a read-only, test-gated Apple Silicon DMG artifact workflow. No secrets, paid signing, publication or inherited release automation. DMG uses ad-hoc signing; notarization is not provided.
- Restored automatic foreground release checks exclusively against Gabriel2069/Orbit-Sleek; validate the repository release URL before offering it. Settings supports manual checks. Installation remains manual pending a trusted signed update channel. No claim of Click-equivalent automatic installation.
- GitHub Actions currently has no confirmed execution. Enable workflows on the fork and run the PR build before distributing. Do not merge or publish before passing tests.

## Signed updates and scope decision
- User deferred cloud-storage cleanup; no cloud deletion or eviction in the current scope.
- Sparkle in-app installation is re-enabled only for the exact Sleek release feed and isolated bundle identifier. Signed feed and Ed25519 archive verification remain mandatory. Automatic downloads are configurable, on by default for signed builds. Installation is gated on completion of destructive operations; no resident monitor.
- Main-branch VERSION changes (or intentional main workflow dispatch) trigger a signed release only when a dedicated public key is configured. Build/tests/signature verification precede publication; no overwrite of an existing release/tag. Incomplete release remains a draft. No Apple Developer ID purchase or notarization. Ad-hoc builds need real Mac install/update testing.
- Signing requires one-time local Keychain generation and GitHub secret + public variable setup (scripts/setup-sleek-update-key.sh). No private key may enter chat or Git history. First signed DMG must be installed manually; prior unsigned builds cannot bootstrap trust automatically. Existing upstream website/feed publishing workflows removed from fork branch, not upstream.
- Corrected the failing packaging test that expected a menu helper. CI remains required; signed update end-to-end test pending.

- CI evidence at 1c603d6: Swift compilation completed; 1,369 tests executed, one skipped and two failures, both legacy menu-helper expectations. Updated those expectations to require the isolated identifier and absence of the startup watchdog. Full rerun and signed update verification are pending.

## Distribution checkpoint
- CI at 9d05b80 passed. DMG job also compiled, passed tests and verified the 8.1 MB disk image (SHA-256 693b41920e65b7c3845fb0e3750dae5ec06dfe2c7dc7e5c78dbee62e7542dcf4); artifact upload failed because .build is hidden by default. Fixed staging to a visible directory.
- Version 1.33.2 is the first intended signed distribution. Signing workflow now checks the dedicated secret and public key before compiling, rather than silently skipping a release if configuration is missing. A verified public release and real update between two installed versions remain the acceptance criteria. No visuals changed.

## 1.33.3 distribution correction
- 1.33.2 signing configuration preflight succeeded (run 49196668612), but the release job attempted cryptographic fixtures before SwiftPM resolved the Sparkle binary tools. No signed release was published.
- Fixed dependency ordering: compile and test before cryptographic fixtures; explicitly require both Sparkle command-line tools. Added fallback upload of the signed verified DMG, digest and feed from a visible directory, and readback of public release inventory. Security checks remain mandatory; no unsigned substitute. Version bumped to 1.33.3 to preserve release immutability and trigger the existing main-branch release policy. No visual changes or additional paid services.

## Orbit Sleek symbol · 1.33.4
- User approved the vector symbol and authorized publication. Original SVGs preserved under branding/orbit-sleek. Orbit Deck blue #6688B8; open monitor, orbit and sparkle; transparent canvas, no tile.
- Native CoreGraphics build renderer reads the approved SVG paths; iconutil creates ICNS. Packaging includes the new ICNS and adaptive SVG. Legacy upstream binaries retained as historical files but no longer used by the shipping packager. Updated icon tests to expect the approved open silhouette instead of an opaque center.
- Only brand assets and packaging changed; no cleanup logic, updater trust, or broader UI redesign changes. Signed 1.33.4 release triggered via version bump; Mac runner and real installed update evidence pending.

## Orbit Midnight presence and motion · 1.33.8
- User requested larger, more expressive compositions and motion comparable in spirit to CleanMyMac. Base cbcbb64 (1.33.7). Retained approved symbol, palette, actions, data, scan/deletion logic and update channel.
- Hero max width 860, artwork 1.60x with responsive stacked fallback, title 36 pt, readable secondary copy, larger native controls and sidebar. Initial window 1100 × 730, original minimum maintained. Finite arrival and hover animations; seven-point page entry, reduced-motion preference honored. Smart Scan uses real measured progress dial, enlarged statistics, descriptive overview cards, and finite result arrival. Shared progress gauges and system health use real data only; unavailable metrics remain N/A. Treemap gets gradient depth and interactive hover without changing geometry or navigation.
- Acceptance: compile and sign, retain all existing operations and confirmation gates, no continuous decorative animation or background sampler, verify real UI on macOS at minimum/default widths, light/dark and Reduce Motion. No independent live macOS visual inspection in this session; release pipeline and installed-update verification pending.

## 1.33.9 · Full-screen adaptation and update cadence
- User reported constrained full-screen layouts, lifeless UI and repeated manual downloads. 1.33.8 signed publication is confirmed; the actual installed-app failure mode is not yet observed. Existing updater checked on a 24h schedule and may install automatically on quit rather than immediately. Sparkle's documented immediate launch check now runs only when automatic checks are enabled; scheduled interval set to 15 min while the app runs, impatience interval 30 min. No duplicate timer or daemon, unchanged signature verification/installation gate. Settings shows last check and error. Startup failure permits explicit retry. Manual check from the app remains the way to bootstrap this improvement from a previously signed version; unsigned builds cannot be upgraded through an untrusted feed.
- FitOrScroll provides measured viewport; shared scan hero fills available width, responds to height, grows artwork up to 2.65x, uses stacked fallback, and retains scrolling on small windows. Smart Scan overview becomes real navigation cards with hover and adaptive columns. Optical monitor is richer, with static orbit/tile illustrations and finite light/rotation changes. Settings no longer clamps to 740 pt. No fake usage metrics or animation loops, no destructive behavior changes. Approval of full-screen screenshots and real in-app upgrade remains pending.

- 1.33.10 follow-up: three flexible columns use the entire workspace rather than leaving empty adaptive-grid slots at large widths. Monitor illustration lighting reacts directly to pointer presence. Manual update button remains available after updater startup failure. No on-device validation yet.

## 1.33.11 · Compact navigation and domain chroma
- User authorized execution of compact sidebar and domain colors. Baseline bb91c3c (parallel approved Crivo 06 branding); original SVGs unchanged. Six stable domains plus Settings, last tool remembered, horizontal tool strip in detail, all existing AppState routes/shortcuts/deep links retained. No destructive action on navigation. Local fade and hover, no collapsing menu or translated pages. Domain accents cyan/lilac/teal/amber/periwinkle alongside Glacier. Color applied to icons, hero light, instruments, buttons, cards and restrained canvas wash. No services, dependency or scan changes.
- Reconciled Crivo 06 icon build: native renderer now supports its gradient mask and 100-unit viewbox; in-app mark matches new approved geometry. No further change to brand source. Signed release pending CI; real macOS visual/update verification still pending.

## 1.33.12 · Native window chrome and updater diagnosis
- User reports ineffective traffic lights and download-only updates. 1.33.11 release succeeded; installed version/location and real Sparkle failure are unknown. Removed title overlay, hidden title configurator, and hidden toolbar background. Restore native title and window controls; decorative background cannot intercept hits. No fake traffic lights or unsafe AppKit overrides.
- Exact signed identity/feed predicate centralized and round-trip tested. Release now mounts actual DMG, checks key, policy and version and runs packaged executable's own configuration probe; no UI or network in probe. Manual-only fallback explicitly says manual installation, not an automatic update. Read-only/translocation reported in settings; Finder reveal and copy diagnostics added. Manual check retries startup without competing background check. Signature requirement and operation gate unchanged. Real installed replacement and live window-control interaction still require evidence. No paid services.
