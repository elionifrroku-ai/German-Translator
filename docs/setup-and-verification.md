# German Translator — setup and verification

Native SwiftUI iPhone app. Display name and intended App Store listing: **German Translator**. Interface language: Albanian. Practice dialogue: German. All lesson processing stays on the iPhone.

Repository: https://github.com/elionifrroku-ai/German-Translator (new app; not part of Spiele).

A copy of this document also lives in the repository at `docs/setup-and-verification.md`. The Cursor Project store path is `/cursor/stores/self/docs/setup-and-verification.md`.

## Setup

1. On a Mac, install **Xcode 16 or later** (iOS 17 SDK or newer).
2. Clone the German-Translator repository and open `GermanTranslator.xcodeproj`.
3. Select the **GermanTranslator** scheme, then an iPhone simulator or a physical iPhone.
4. Build and run. Signing: set your Development Team in the target if you install to a device.
5. Optional core tests without Xcode UI:

```bash
swift test --parallel
./scripts/verify.sh
```

A fresh install already contains the original offline lesson **Beim Bäcker am Morgen** / **Në furrën e bukës në mëngjes**, with German dialogue, Albanian translations, comprehension questions, and tutor turns.

## Model and hardware requirements

| Capability | Requirement | Fallback if missing |
|---|---|---|
| App UI and bundled lesson | iPhone, **iOS 17.0+** | None. This is the minimum. |
| On-device German speech recognition | iOS Speech framework, German locale `de-DE`, **on-device** recognition (`requiresOnDeviceRecognition`) | Import SRT/VTT captions, audio/video plus captions, or a pasted German transcript. |
| Apple Translate German → Albanian | iOS 18+ Translation framework, languages **de** and **sq** downloaded on the phone | Built-in on-device German–Albanian lexicon. Never a cloud translator. |
| Apple Intelligence tutor | Foundation Models, where the system reports the on-device model as available | Deterministic tutor from the transcript (questions, keyword scoring, Albanian feedback, German example). |
| Local playback | AVSpeechSynthesizer (`de-DE`) for bundled text; AVPlayer for imported media | Bundled lesson still playable via on-device speech synthesis. |

Recommended hardware for speech, translation, and (where offered) Foundation Models: a recent iPhone that can install the German speech model and, if you want Apple Translate, the Albanian translation language pack. Verify transcription and translation quality on that device before treating a model as the default. If quality is poor, keep captions + the lexicon tutor; do not enable a cloud fallback.

There are **no API keys**. Transcripts, answers, links, and progress are JSON files in the app’s Application Support directory on the iPhone.

## What needs internet

These features need a network:

- **Find videos by topic** (YouTube search, Google Videos search)
- **Stream a saved remote link** from YouTube, Vimeo, Google, or another provider (the original player/page is used; the app does not re-host the file)

These work in **airplane mode** once the content is on the phone:

- Bundled lesson, including listen / translation / questions / tutor
- Saved progress and the daily plan
- Imported video, audio, SRT/VTT, and pasted transcripts
- On-device lexicon translation and deterministic tutoring
- Installed Apple speech or translation models (they must already be on the device; downloading a language pack itself needs internet)

If a pasted link has no accessible transcript, the app does not scrape captions from the network. It tells the learner (in Albanian) to import SRT/VTT, media, or a pasted German transcript.

The home screen and Plan → Cilësimet show **Versioni** and **Ndërtimi** from `CFBundleShortVersionString` / `CFBundleVersion` (Xcode `MARKETING_VERSION` 1.0 and `CURRENT_PROJECT_VERSION` 2). Testers should confirm that line before reporting device results.

## Verification results (1 Dec 2026, Europe/Berlin)

Pre-push scan of files and commit history: no credentials, API keys, personal media/transcripts, model weights, or Xcode/Swift build artifacts in the published tree.

| Check | Result |
|---|---|
| `swift test` (Swift 6.1.2, Linux x86_64), 1 Dec 2026 ~14:14 Europe/Berlin | **24 tests, 0 failures** (caption parsing, lesson progression, difficulty adaptation, saved progress, CEFR estimates, daily plan, URL timestamps, offline lexicon) |
| `swift test` after AppVersion + pbxproj/CI wiring (this Linux VM) | **Not rerun here** — Swift toolchain is not installed on this agent. |
| GitHub Actions `Swift package tests` (`ubuntu-24.04`, Swift 6.1.2), 1 Dec 2026 ~14:25 Europe/Berlin | **Success** — 26 XCTest cases ran (24 previous + 2 AppVersion). Job [142672238686](https://github.com/elionifrroku-ai/German-Translator/actions/runs/46655926123/job/142672238686). |
| `xcodebuild` (this VM) | **Pending** — no Mac / Xcode in this Project. |
| GitHub Actions `Xcode scheme build` (`macos-15`, Xcode 16.4, generic iOS), 1 Dec 2026 ~14:24 Europe/Berlin | **BUILD SUCCEEDED** with `SwiftCompile` of all 25 app Swift files (App, Core, Services, Views), including AppVersion.swift. Job [142672239229](https://github.com/elionifrroku-ai/German-Translator/actions/runs/46655926123/job/142672239229). Not a device install. |
| Physical iPhone, airplane mode: import local media | **Pending** — no self-hosted Mac or iPhone in this Project |
| Physical iPhone, airplane mode: transcribe German on-device | **Pending** |
| Physical iPhone, airplane mode: translate an excerpt into Albanian | **Pending** |
| Physical iPhone, airplane mode: complete a tutor conversation | **Pending** |

History was not rewritten. Additive commits on `cursor/german-translator-ios-50c4`. Remote `main` remains `19e0c94`.

**Pull request:** https://github.com/elionifrroku-ai/German-Translator/pull/1

## Checks that remain pending

Run these on a Mac / supported iPhone in **airplane mode** before App Store submission:

1. Import local video or audio and confirm German **on-device** transcription.
2. Translate an excerpt into Albanian with Apple Translation (if de→sq is installed) and compare with the lexicon fallback.
3. Complete a 2–3 turn tutor conversation with typed German answers, including Albanian feedback and a German example.
4. Confirm YouTube/Google discovery and remote playback **fail closed** without internet, while the bundled lesson still runs.
5. Pause mid-lesson, force-quit, reopen, and confirm excerpt index, step, and timers resume.
6. On a Mac: `xcodebuild -project GermanTranslator.xcodeproj -scheme GermanTranslator -destination 'generic/platform=iOS' build` and confirm the log contains Swift compile steps, then a signed device install. This Project has **no connected self-hosted Mac or iPhone** — do not treat GitHub Actions as a device install.

Until those pass, treat Apple Speech / Apple Translation / Foundation Models as optional accelerators on top of the bundled offline lesson and imported captions.
