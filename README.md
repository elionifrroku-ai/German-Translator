# German Translator

Native SwiftUI iPhone app that teaches German to Albanian speakers with video excerpts, Albanian translations, and short on-device tutor conversations.

The home-screen and App Store display name is **German Translator**. The interface is Albanian. Practice dialogue is German. Speech recognition, translation, lesson generation, and tutoring stay on the iPhone. There is no cloud API and no API keys.

## Open in Xcode

1. Install Xcode 16 or later on a Mac.
2. Open `GermanTranslator.xcodeproj`.
3. Select the **GermanTranslator** scheme and an iPhone simulator or a physical iPhone (iOS 17+).
4. Build and run. A fresh install includes the offline lesson **Beim Bäcker am Morgen**.

Full setup, model/hardware requirements, internet vs airplane-mode behavior, and pending device checks:

- In this repository: [`docs/setup-and-verification.md`](docs/setup-and-verification.md)
- Cursor Project store (canonical for this work): `/cursor/stores/self/docs/setup-and-verification.md`

## What needs internet

- Searching YouTube or Google Videos by topic
- Streaming a saved remote link from the original provider

Imported media, installed speech/translation models, the bundled lesson, captions, and saved progress work without a network.

## Tests

```bash
swift test --parallel
# on a Mac with Xcode:
xcodebuild -project GermanTranslator.xcodeproj -scheme GermanTranslator -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```
