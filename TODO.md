# ProVoc – open issues

## Where we stopped (2026-11-29)

- **Released:** v0.95 (`v0.95-4.2.3reboot`, GitHub pre-release, universal arm64+x86_64, ad-hoc
  signed with hardened runtime, **not** Developer-ID signed or notarized). About box shows
  "4.2.3 reboot v0.95". `master` is pushed and matches the tag.
- **Next steps, in the order we planned:**
  1. Test more thoroughly (see "How to test" below), especially the *Release* build: all four
     test kinds, printing, card printing, Preferences, Inspector, resizing, saving via the UI.
  2. Easy items next: remove dead remnants, the empty `/tmp/ProVoc<hex>` folders after saves,
     the remaining nil-literal sites, the Inspector panel starting off screen.
  3. Update the Status section of `README.md` (Releases already points to v0.95): it still says
     "Intel only, macOS 12.4, untested on Apple Silicon"; the build is now universal and runs on
     the current macOS on Apple Silicon.
  4. Developer ID signing + notarization once the paid Apple Developer membership exists
     (then: `security find-identity -v -p codesigning`, `xcrun notarytool store-credentials`,
     sign Release, zip with `ditto -c -k --sequesterRsrc --keepParent`, notarize, staple, `spctl`).
  5. Bigger items: file-wrapper saving, AVFoundation movies/recording, Dark Mode.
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
- UI inspection from the terminal is not possible (no screen-recording/accessibility permission).
  What worked: run under the Xcode debugger, `process load` a small helper dylib to dump windows
  and render views to PNG, drive scripting via `osascript` against the app (the sdef commands).
  lldb stops on every ObjC exception, even handled ones; disable the `objc_exception_throw`
  breakpoint when calling code that throws internally.
- Test documents: Spanish (small), Srpski, Kroatisch (has an empty Media folder), Japanese (large).

Items below are roughly ordered by value. "Tested" means checked in the running app on copies of
documents.

## Bugs / correctness

- **Nil in collection literals.** The 2013 conversion to modern ObjC syntax (0a8ca00) turned
  nil-terminated `arrayWithObjects:` / `dictionaryWithObjectsAndKeys:` calls into literals, which
  throw on nil. Fixed so far: slideshow second slide, pasteboard media path, undo snapshots
  (`-data`, `-presetData`). Known remaining, low probability:
  - `ProVocDocument.m` `usedLanguageSettings` and the language-change undo data (nil source/target
    language in old documents or missing preferences)
  - `ProVocDocument+Lists.m` label color blending (`blendedColorWithFraction:` can return nil)
  - `ImageExtensions.m` font attributes (Arial missing)
  - The save dictionaries in `ProVocDocument.m` (`dataRepresentation`, `fileWrapperRepresentationOfType:`)
    use view outlets and would throw for a document without a window
  - Worth a systematic pass over every `@[...]` / `@{...}` that contains a method call result.
- **Compiler warnings still worth a look** (`xcodebuild ... | grep warning`): ~60
  `-Wshorten-64-to-32`, deprecated-API uses (`NSRunAlertPanel`, `beginSheet…`, `runModalForTypes:`,
  `NSArchiver`/`NSUnarchiver`, `NSUnarchiveFromData` bindings in Preferences/Tester/CardController
  xibs, `lockFocus`, `compositeToPoint:`, `convertBaseToScreen:`). They still work today.
- `ProVocInspector` panel is created at y = -319 (mostly off screen on a laptop display);
  check `ARInspector` placement / saved frame.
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
  media in `/tmp`. Also, **empty `/tmp/ProVoc<hex>` directories are left behind** after saves.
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
- `ExtendedCell.m` uses `compositeToPoint:` with manual flip handling (label images in tables).

## Release / distribution

- Signing identity, team, notarization workflow are not set up: no Developer ID certificate yet
  (needs the paid membership). Release builds are ad-hoc signed with hardened runtime and pass
  `codesign --verify --strict --deep`; users must use "Open Anyway" / remove the quarantine flag
  (documented in the release notes). Hardened runtime has not been exercised with recording
  (needs the audio-input entitlement once recording returns).
- `README.md` Status section is out of date (see "Where we stopped").
- Version strings: `CFBundleVersion` is `4.2.3 reboot v0.95` (not a dotted number, which the App
  Store / some tooling want; it is shown in the About box via `ARAboutDialog.m`, so changing it
  means showing `CFBundleShortVersionString` instead). `CFBundleIdentifier`, `CFBundleSignature`, copyright and Credits.rtf still name Arizona Software.
- Spotlight: the old importer was removed. A new 64-bit mdimporter (or Core Spotlight) would be
  needed for `ProVocSpotlighter` search to find words inside documents.
- The Help is bundled HTML opened in the browser (Help Book format is no longer supported); the
  index/images are from 2006 and mention removed features (widget, iPod, QuickTime, sharing).
- Remove remaining dead remnants: `ProVocDocument+WidgetLog`, iPod leftovers (`iPod.scpt`,
  `removeMediaOtherThan:`), Gestalt/`systemVersion` checks, unused Carbon/Automator framework
  references, "Leopard only" branches.
- Localizations other than English were removed during the port (e169e95); the Base/en split
  should be revisited if translations are wanted again.

## Low priority

- **Automator actions** (`Actions/`): not part of any build target. `ImportFileAction` was repaired
  (source only); none of them are built or shipped, and not tested.
- Convert deprecated pre-ARC patterns (`NS_DURING`, `NSEnumerator` loops) – only if the code is
  touched for other reasons; the project is still manual retain/release.
