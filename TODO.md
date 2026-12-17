# ProVoc – open issues

## Where we stopped (2026-11-29)

- **Released:** v0.95 (`v0.95-4.2.3reboot`, GitHub pre-release, universal arm64+x86_64, ad-hoc
  signed with hardened runtime, **not** Developer-ID signed or notarized). About box shows
  "4.2.3 reboot v0.95".
- **Done after v0.95 (on `master`, not released yet):** easy cleanup — dead code removed
  (widget log, iPod, OS version checks, Carbon/Automator refs), empty temp media folder removed
  after saves (temp folder now under `NSTemporaryDirectory()`), remaining nil-literal sites made
  safe (save dictionaries, languages, label/result colors, badge font), Inspector panel kept on
  screen, README status updated. Runtime-checked: save with media (media kept, no temp folder
  left), Inspector frame on screen, launch without exceptions.
- **Warnings and deprecations (on `master`, not released yet):** normal build has 0 source
  warnings; with `GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=YES` 6 deprecations remain; Xcode's
  "recommended settings" were applied (objectVersion 54: Xcode < ~13 can no longer open the
  project) and its stricter flags leave 9 `-Wdeprecated-implementations` (see Bugs below).
  Replaced: KVO `setKeys:`, table selection APIs, NSArchiver colors (now keyed archives, old data
  still read and migrated once at launch via `PVColorDataTransformer`/`migrateArchivedColors`),
  document (un)archiving helpers, panels → sheets/completion handlers, NSRunAlertPanel → NSAlert,
  NSFileManager error APIs, image drawing (`drawWithBottomLeftAtPoint:`), pasteboard types,
  UTType file-type checks, date formatting. Visible change: "Last answered" shows a short local
  date. Runtime-checked (copies): open/export/save with media/reopen, word list and preset icons,
  full-screen test + results panel, empty-document alert, history chart, Preferences window.
- **Next steps, in the order we planned:**
  1. Click-through done 2026-12-17 (Haiku agent, UI scripting, copies only). PASS: Import sheet +
     Undo, Save via menu (saved words keep `IndexInFile`), Save As, language swap + Undo,
     "Empty Document" alert (OK, Help opens the bundled help in the browser), card printing
     window, File > Print (after fixing a crash, see 5a6c206; preview + Save as PDF + second run).
     PARTIAL: Export sheet (works; the typed file name didn't land), MCQ test (no screenshot),
     Inspector (on screen; pane collapse not tested). NOT TESTED (not automatable this way):
     drag & drop, timer-elapsed alert, Services "translate". Follow-ups resolved: the spurious
     "file changed by another application" on save came from creating `<package>/Media` on demand
     (de2a949, now records the new date); "could not read archive" on text import came from probing
     text files as archives (769a27e); "CGContextClipToRect: invalid context 0x0" during printing
     comes from AppKit's print panel (backtraces via `CG_CONTEXT_SHOW_BACKTRACE=1` show only
     NSCollectionView layout in the print options UI) — not ours, ignored.
     Note for agents: their Bash runs sandboxed, which blocks Accessibility and screen capture —
     allow `dangerouslyDisableSandbox` only for `osascript`/`screencapture` commands. The Mac must
     be unlocked (screenshots are black and System Events sees nothing while locked).
  2. Cut a v0.96 release once tested.
  3. Developer ID signing + notarization once the paid Apple Developer membership exists
     (then: `security find-identity -v -p codesigning`, `xcrun notarytool store-credentials`,
     sign Release, zip with `ditto -c -k --sequesterRsrc --keepParent`, notarize, staple, `spctl`).
  4. Bigger items: file-wrapper saving, AVFoundation movies/recording, Dark Mode.
- Decisions still open: keep bundle id `ch.arizona-software.provoc`? (kept so far, preserves
  preferences); what the bundle identifier/copyright/Credits should say.

## How to work on this (practical notes)

- **Never modify the user's real documents in `~/Documents` (`*.pvoc`).** Test only on copies
  (e.g. `cp -Rp ~/Documents/X.pvoc /tmp/pvoc-test/`). Record `shasum` of the originals before a
  session and check them after. The app reopens the most recent document at launch
  (`applicationShouldOpenUntitledFile:`), which can be an original: close it without saving.
  The shared Xcode scheme has "ignore persistent state" on (untracked `xcshareddata`).
- Build: `xcodebuild -project ProVoc.xcodeproj -scheme ProVoc -configuration Release
  -derivedDataPath /tmp/provoc-release build ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO`.
  Xcode may build from a stale in-memory copy of `project.pbxproj` after external edits; a
  command-line build with a fresh `-derivedDataPath` is the reliable check.
- GitHub CLI lives at `/opt/local/bin/gh` (MacPorts, not on the default PATH); it is logged in as
  `fgp`. Release recipe: bump version in `Resources/Info.plist` (`CFBundleVersion`,
  `CFBundleShortVersionString`), commit, build, zip, `git tag -a`, push, `gh release create`.
- Screen capture works (`screencapture -x -o -l <windowID>` captures one window even when
  covered; get window IDs from `[window windowNumber]`). UI scripting via System Events works too
  (Xcode has the Accessibility permission): `osascript -e 'tell application "System Events" to
  tell process "ProVoc" to ...'` can click buttons, pick menu items and type. It acts on the real
  screen, so the user should not use mouse/keyboard meanwhile, and it must only target ProVoc.
  Other ways of driving the app: run under the Xcode debugger,
  `process load` small helper dylibs from /tmp to list windows, start tests, save documents, and
  drive scripting via `osascript` (the sdef commands). Calls into modal loops must be scheduled
  with `performSelector:...afterDelay:inModes:@[NSModalPanelRunLoopMode]`. lldb stops on every
  ObjC exception, even handled ones.
- **Never edit `ProVoc.xcodeproj/project.pbxproj` while Xcode has the project open** (Xcode blocks
  it and it can crash Xcode); ask the user to change project settings in Xcode.
- Delegation: code changes in parallel Sonnet agents (git worktrees branch from `origin/master`,
  so push or rebase first), runtime testing in Haiku agents.
- Preferences backup taken before the color-archive migration: `/tmp/provoc-prefs-backup-20261129-1714.plist`
  (`defaults import ch.arizona-software.provoc <file>` restores it).
- Test documents: Spanish (small), Srpski, Kroatisch (has an empty Media folder), Japanese (large).

Items below are roughly ordered by value. "Tested" means checked in the running app on copies of
documents.

## Bugs / correctness

- **Nil in collection literals** (from the 2013 conversion to literals, 0a8ca00): all known sites
  are fixed and a systematic pass was done. Judged low risk and left alone: Inspector export
  dictionaries, PrintView page title, ResultView `addResult:`. A document saved without a window
  stores WindowWidth/Height 0 (as the original code did); reopening it might give a tiny window.
- **Remaining warnings:** 9 `-Wdeprecated-implementations` (old NSDocument load/save overrides in
  ProVocDocument.m and `openDocumentWithContentsOfURL:display:error:` in ProVocAppDelegate.m —
  part of the saving rewrite; `pasteboard:provideDataForType:` and `tableView:writeRows:toPasteboard:`
  in ProVocDocument+Lists.m — drag/copy modernization). With deprecation warnings on, also: the
  undo archiver (`PseudoKeyedArchiver`/`Unarchiver` subclass NSArchiver/NSUnarchiver), `QCView`,
  NSPrintOperation `setAccessoryView:`, `changeFont:` call, `outlineView:writeItems:toPasteboard:`.
  Two xib warnings: NSToolbarSeparatorItem and an old-style box in ProVocDocument.xib.
- The Spotlight-search path in `ProVocAppDelegate openDocumentWithContentsOfURL:display:error:`
  may no longer be called since the startup reopen uses the async API (only matters for opens
  coming from a Spotlight search).
- Leftover localized strings without callers: iPod strings, "Open Old Format Alert" strings.
- Window restoration: `applicationShouldOpenUntitledFile:` re-opens the most recent document at
  every launch (including debug runs). Consider making this a preference.

## Features removed or disabled (no replacement yet)

- **Movies** (QTKit removed): playback in tests, slideshow, MCQ and inspector; movie import;
  movie poster images. Dead code is still present (`ProVocMovieView`, `ProVocMovieViewContainer`,
  commented-out QT blocks, `hasQTKit`, `ProVocTesterMovieView`). Replacement sketch: `AVPlayerView`
  subclass bound to `movie`, `AVURLAsset` for sizing/posters, UTType checks via `UTTypeMovie`.
  Existing documents keep their movie files on load/save.
- **Recording** of sound, images and movies (all `canCapture*` return NO, `SoundRecorderController`
  is a stub). Needs AVAudioRecorder / AVCapture, plus `NSMicrophoneUsageDescription` and
  `NSCameraUsageDescription`, and the audio-input / camera entitlements under hardened runtime.
- Document submission, Dashboard widget check, "Download Vocabulary", "Discover Features" were
  removed (vendor site and FTP gone).
- Nature background removed (it only linked to Mac OS X 10.4 system pictures).

## Saving

- Media files are moved out of the package into `/tmp/ProVoc…` before every save and moved back
  afterwards (`moveUsedMediaFromFile:…`, `moveUsedMediaIntoBundle:`). Tested: saving in place with
  new and with existing media keeps the media, but a crash or failed save in between would leave
  media in the temp folder. (Empty temp folders are now removed after saves; pasted media
  staged there stays until the app quits.)
  Proper fix: implement `fileWrapperOfType:error:` / `readFromFileWrapper:ofType:error:` with a
  `Media` directory wrapper that reuses existing wrappers; drop the move logic. The code still
  uses pre-10.4 overrides (`fileWrapperRepresentationOfType:`, `loadFileWrapperRepresentation…`,
  `writeToFile:ofType:originalFile:saveOperation:`), which AppKit still bridges.
- Not verified at runtime: Cmd-S through the UI, autosave (`autosaveDocumentWithDelegate:` is a
  legacy hook and may not be called), saving an old flat `.ProVoc` document ("Save As New Format").
- The document type entries in `Info.plist` have no `LSItemContentTypes` on purpose: with them
  `fileType` becomes the UTI, but the save code compares it with `"ProVocDocumentPackage"`.
  Switch both together when saving is modernized.

## Appearance

- **Dark Mode:** colors are hard-coded (history chart, inspector title bar, white/grey xib
  backgrounds, black text). Stopgap in place: `NSRequiresAquaSystemAppearance = YES` in Info.plist;
  real fix: semantic colors, then remove the key.
- Controls are larger than in the 10.4 layouts; some xib layouts are tight. All xibs use
  autoresizing masks (no Auto Layout); check Preferences, Inspector, card editor and document
  window at various sizes.
- Quartz Composer backgrounds (`PlugIns/*.pvback`, `QCView`) work but QC is deprecated.

## Release / distribution

- Signing identity, team, notarization workflow are not set up: no Developer ID certificate yet
  (needs the paid membership). Release builds are ad-hoc signed with hardened runtime and pass
  `codesign --verify --strict --deep`; users must use "Open Anyway" / remove the quarantine flag
  (documented in the release notes). Hardened runtime has not been exercised with recording
  (needs the audio-input entitlement once recording returns).
- `README.md`: keep the Releases link and Status section current with each release.
- Version strings: `CFBundleVersion` is `4.2.3 reboot v0.95` (not a dotted number, which the App
  Store / some tooling want; it is shown in the About box via `ARAboutDialog.m`, so changing it
  means showing `CFBundleShortVersionString` instead). `CFBundleIdentifier`, `CFBundleSignature`, copyright and Credits.rtf still name Arizona Software.
- Spotlight: the old importer was removed. A new 64-bit mdimporter (or Core Spotlight) would be
  needed for `ProVocSpotlighter` search to find words inside documents.
- The Help is bundled HTML opened in the browser (Help Book format is no longer supported); the
  index/images are from 2006 and mention removed features (widget, iPod, QuickTime, sharing).
- Help pages still describe removed features (`ipod.html`, widget, QuickTime).
- Localizations other than English were removed during the port (e169e95); the Base/en split
  should be revisited if translations are wanted again.

## Low priority

- **Automator actions** (`Actions/`): not part of any build target. `ImportFileAction` was repaired
  (source only); none of them are built or shipped, and not tested.
- Convert deprecated pre-ARC patterns (`NS_DURING`, `NSEnumerator` loops) – only if the code is
  touched for other reasons; the project is still manual retain/release.
