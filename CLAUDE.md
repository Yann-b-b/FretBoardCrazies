# FretBoardMastery

iOS and macOS SwiftUI app. Xcode project `audio_listen.xcodeproj`, scheme `audio_listen`.
On this machine every `xcodebuild` and `xcrun` call needs
`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

## Every visible state has a frame

Nothing the player can see ships unseen. The frame catalogue in
`audio_listenUITests/Frames/FrameCatalogue.swift` lists every state of the app, how to reach it,
and what must be visible in it. `scripts/frames.py` captures the catalogue in light and dark on
a landscape iPhone simulator and compares each frame with its approved copy in `frames/approved/`.

- A change that adds or alters anything visible adds or updates catalogue entries in the same
  piece of work. A state the catalogue cannot reach yet gets a new fixture option in
  `audio_listen/DI/FrameFixture.swift` rather than being left out.
- Before calling visual work done, run `python3 scripts/frames.py`, open every frame it reports
  as new or changed, and check it against its `expect` text. Say which frames were looked at
  and what was wrong with them.
- Run `python3 scripts/frames.py --approve` only after those frames have been looked at and the
  owner has agreed to the new look. Commit `frames/approved/` with the change.
- A defect seen in a frame is reported even when it is outside the current task.

## Tests

- App unit tests: `xcodebuild test -project audio_listen.xcodeproj -scheme audio_listen
  -destination "platform=iOS Simulator,name=iPhone 17 Pro" -only-testing:audio_listenTests`
- Script and layering tests: `cd scripts && python3 -m pytest`. `test_architecture.py` fails when
  a layer imports a framework it should not (Domain stays on Foundation and Combine,
  Presentation never imports the audio engine).
