# Baby Buddy for Android — Flutter interface

A companion app for the [Baby Buddy web platform](https://github.com/jairomr/babybuddy),
with a new Flutter interface designed around quick, everyday care logging.
The current development version is **0.6.0+12**, personalized as **Maria Morgana**.

The Flutter source is in [`mobile/`](mobile/). The original Kotlin/Java application
remains in `app/` as a reference during migration. This is a separate preview app,
not an update to the original Play Store application.

## New screens

These are actual Flutter widget previews using fictional test data. They illustrate
the interface; they are not screenshots of family records or proof of device testing.

### Daily care and medications

<p>
  <img src="doc/images/flutter/home-light.png" width="280" alt="Home screen with child selection and quick care timers">
  <img src="doc/images/flutter/medications-light.png" width="280" alt="Medication schedule with Give now and earlier administration actions">
</p>

### Events, daily summary and notes

<p>
  <img src="doc/images/flutter/events-light.png" width="260" alt="Events and reminder settings for an example child">
  <img src="doc/images/flutter/summary-light.png" width="260" alt="Daily care summary showing counts and time since the last care record">
  <img src="doc/images/flutter/notes-light.png" width="260" alt="Note editor with tag categories and multiple file attachments">
</p>

## Features

- Configurable server login, child selection and profile photos.
- Quick feeding, sleep, pumping, tummy-time and diaper logging, with familiar
  activity icons and direct choices.
- Elapsed timers and reusable countdowns, including presets such as burping.
- Medication schedules and confirmations using the actual administration time.
- Events, appointments and locally scheduled Android reminders.
- A daily summary with counts, durations and time since the last care record.
  Feeding intervals start at the end of the previous feeding.
- Configurable feeding/diaper interval alerts and visual interval indicators.
- Notes with categorized/color-coded tags, private photos and files, drafts,
  and opening/editing from the journal. Limits: 20 files per upload, 10 MB per
  file and 90 MB total.
- Journal links to the new web platform, encrypted session/draft storage,
  English/Brazilian Portuguese localization, and light/dark themes.

See [feature specifications and validation](.spec/README.md) for implementation
status, test evidence and remaining work.

## Connect to your server

The app starts with a login screen. Enter your server's address, username and
password in the app; no family server or credentials need to be embedded in a build.

Use the [companion server fork](https://github.com/jairomr/babybuddy) with its
`/api/v2/` endpoints. A server exposing only the original `/api/` is not supported
by this Flutter client. The browser may require its own login when opening the
web platform from the journal.

The current APK targets **ARM64 Android devices, Android 10 / API 29 or later**.
Its application ID is `org.babybuddy.preview.babybuddy_mobile`, allowing installation
alongside the legacy app. Local data from the Kotlin app is not automatically imported.

## Build the Flutter APK

Builds run in Docker, using the pinned Flutter image in
[`tools/flutter/Dockerfile`](tools/flutter/Dockerfile). You need Git, Docker,
a Bash-compatible terminal, internet access and enough memory for Flutter/Gradle.
The examples below limit the container to 4 CPUs and 8 GB RAM; adjust them for
your build host. No local Flutter or Android SDK installation is required.

### Prepare the build image

From the repository root:

```bash
docker build -t babybuddy-flutter:3.38.3 -f tools/flutter/Dockerfile .
```

Flutter **3.38.3** is pinned by digest. The container script downloads dependencies
and prepares the third-party icons with their existing attribution requirements.

### Compile and validate

```bash
docker run --rm --cpus=4 --memory=8g \
  --mount "type=bind,src=$PWD,dst=/workspace" \
  --mount type=volume,src=babybuddy-flutter-pub,dst=/root/.pub-cache \
  --mount type=volume,src=babybuddy-flutter-gradle,dst=/root/.gradle \
  --mount type=volume,src=babybuddy-flutter-maven,dst=/root/.m2 \
  --mount type=volume,src=babybuddy-flutter-sdk,dst=/opt/android-sdk-linux \
  --mount type=volume,src=babybuddy-flutter-signing,dst=/root/.android \
  babybuddy-flutter:3.38.3 bash tools/flutter/container.sh check
```

The script checks shell syntax and Dart formatting, runs `flutter analyze`,
Flutter unit/widget tests with coverage, Android native unit tests
(`:app:testDebugUnitTest`), and builds an ARM64 debug APK.

| Artifact | Location in your checkout |
| --- | --- |
| ARM64 debug APK | `mobile/build/app/outputs/flutter-apk/app-debug.apk` |
| Dart coverage | `mobile/coverage/lcov.info` |

The app label is Maria Morgana; the generated APK filename is `app-debug.apk`.
Docker writes build files to the mounted checkout. On Linux, files can be owned
by the container user; use a dedicated build checkout if needed.

### Format and render example screens

Use the same `docker run` command, replacing the final action `check` with:

| Action | Result |
| --- | --- |
| `format` | Format/fix Dart sources in the mounted checkout; review the diff |
| `preview` | Render synthetic widget previews into `mobile/test/previews/` |

Run actions sequentially against a checkout. Previews use fictional data and do
not change the app's normal server-login flow.

### API integration tests

The `api` action runs the broader HTTP contract suite; `notes-api` runs the notes
contract alone. Both require a separately prepared, disposable backend container
named `babybuddy-mobile-api-test`, reachable on Docker network
`babybuddy-mobile-test`. Add `--network babybuddy-mobile-test` to the command
above and replace `check` with the desired action.

These actions do not provision the backend. Use synthetic records only; never
point tests that write data at a family's server. Test setup/evidence is recorded
in the [server integration feature](.spec/features/003-server-connection-and-diaper-color/tasks.md)
and [notes feature](.spec/features/014-note-tags-and-attachments/tasks.md).

## Signing and release status

These commands produce a **debug preview APK**, not a store-ready signed release.
The `babybuddy-flutter-signing` volume persists the debug signing material across
builds. For an existing installation, restore/use its original signing key before
building an update: a different key will prevent installation over that APK.
Do not commit signing keys or delete the signing volume as part of routine cleanup.

The Gradle release configuration still references debug signing. Production
signing, store publishing and migration from the legacy app require separate
work. A successful build does not prove that upgrades, notifications or attachment
flows work on a physical device.

## Notifications and remaining work

Reminders use Android's local scheduling and require the relevant notification
and exact-alarm permissions. They can fire with the app closed **after being
synchronized**, but the app does not fetch new server changes in the background.
Open/refresh it regularly to renew schedules and receive other caregivers' changes.

Countdowns also have local reminder support. Physical-device delivery, reboot,
battery restrictions, attachment selection and external-file opening still need
separate validation. See the [mobile guide](mobile/README.md) and feature tasks
for current limitations. QR login and parts of native editing/deletion remain
incomplete; notes have their own implemented native editing flow.

## Legacy app and licenses

The [original README and build instructions](README.legacy.md) describe the
Kotlin/Java app, its store links and its separate toolchain. They do not describe
the Flutter preview or its installation identity.

Code is available under the [MIT License](LICENSE.md). Third-party media retains
its own attribution requirements: see [ATTRIBUTIONS.md](ATTRIBUTIONS.md) and the
in-app credits. Flutter's icon download script preserves those credits.
