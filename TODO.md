# ProVoc – open issues

State after the modernization work (deployment target macOS 12, builds with the current SDK).
Items are roughly ordered by value. "Tested" means checked in the running app on copies of documents.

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
- `+[SoundRecorderController sharedController]` and `sharedGrabber` return a new object on every call.
- `ProVocPreferences` xib: nib loading logs "Failed to connect (mUpdateView) outlet" – remove the
  stale outlet connection.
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
  backgrounds, black text). Quick stopgap: `NSRequiresAquaSystemAppearance = YES` in Info.plist;
  real fix: semantic colors.
- Controls are larger than in the 10.4 layouts; some xib layouts are tight. All xibs use
  autoresizing masks (no Auto Layout); check Preferences, Inspector, card editor and document
  window at various sizes.
- Quartz Composer backgrounds (`PlugIns/*.pvback`, `QCView`) work but QC is deprecated.
- `ExtendedCell.m` uses `compositeToPoint:` with manual flip handling (label images in tables).

## Release / distribution

- Signing identity, team, notarization workflow are not set up (Release builds are ad-hoc signed
  with hardened runtime and pass `codesign --verify --strict --deep`).
- Version strings: `CFBundleVersion` is `4.2.3 reboot v0.91` (must be a dotted number for the
  App Store / notarization tooling) and is shown in the About box via `ARAboutDialog.m`.
  `CFBundleIdentifier`, `CFBundleSignature`, copyright and Credits.rtf still name Arizona Software.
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
