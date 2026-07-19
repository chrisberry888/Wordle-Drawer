# Wordle Drawer

Wordle Drawer turns a hand-drawn six-row Wordle feedback grid into six guesses
that reproduce it against a supplied five-letter answer. Tap each tile to cycle
gray → green → yellow, enter the answer, and generate the matching words.
Everything—including the word data—runs locally with no backend or network
request.

The app targets Android phones and Linux desktop from one Flutter codebase.

## Behavior and design

- The responsive 6×5 grid is capped at 340 logical pixels wide, so it stays
  usable on a phone without becoming oversized on desktop.
- Tiles include a subtle symbol, tooltip, focus treatment, and semantic row,
  column, and state label; feedback is not communicated by color alone.
- The answer accepts exactly five ASCII letters, is normalized to lowercase,
  and does not have to be present in the bundled dictionary.
- Scoring uses Wordle's exact two-pass duplicate-letter rules.
- Common candidates are searched first. The broad accepted list remains as a
  fallback, and a candidate may be reused for multiple rows.
- An all-green row before row six is rejected because a real Wordle game would
  have ended. An all-green sixth row returns the supplied answer itself.

## Project structure

```text
assets/words/                 Bundled accepted and common word assets
android/                      Android runner and Gradle configuration
linux/                        GTK Linux runner and CMake configuration
lib/models/                   Tile feedback model
lib/screens/                  Main application screen and state
lib/services/                 Scoring, generation, and cached asset loading
lib/theme/                    Midnight-blue Material theme
lib/widgets/                  Accessible grid and generated-result widgets
test/                         Unit, asset, and widget tests
tool/prepare_word_assets.py   Reproducible word normalization/ranking tool
tool/build_appimage.sh        Optional AppImage bundle helper
```

## Offline word data

`assets/words/accepted_guesses.txt` contains 14,834 normalized five-letter
candidates derived from Tab Atkins Jr.'s MIT-licensed `wordle-list`.
`assets/words/common_words.txt` contains 682 candidates ranked by their position
in Filip Hracek's MIT-licensed `english_words` frequency data. A small manually
reviewed exclusion list removes several offensive entries while generating the
assets.

These assets are a practical open-source approximation of words likely to be
accepted by Wordle. They are **not** claimed to be identical to the current or
proprietary New York Times accepted-guess list. The New York Times can change
its list independently.

At runtime, both files are loaded once through Flutter's asset bundle, cleaned
defensively, merged into common-first order, and cached. The application never
makes a network request.

Source details and license texts are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
To regenerate the checked-in assets (network is required only for this developer
step):

```bash
python3 tool/prepare_word_assets.py
```

The script also accepts local inputs for a reproducible/offline developer run:

```bash
python3 tool/prepare_word_assets.py \
  --accepted-source /path/to/wordle-list/words \
  --common-source /path/to/english_words/data/word-freq-top5000.csv
```

Python is not used or required by the Flutter application.

## Prerequisites

- Flutter 3.44.6 stable with Dart 3.12.2 or a newer compatible stable SDK
- Android Studio/Android SDK command-line tools and a supported JDK for Android
- A Linux C/C++ desktop toolchain for Linux builds

Run `flutter doctor -v` after installing the toolchain and resolve the Android
and Linux sections relevant to your build.

### Arch Linux dependencies

This project was verified on Arch Linux with Flutter 3.44.6. The audited
computer already had the complete Linux build toolchain, but did not have a
persistent Flutter SDK, Android SDK, Android device/emulator, or Java 17. Java
26 alone is not the toolchain used for the verified Android builds.

Install the Linux packages that Flutter actually checked during this audit:

```bash
sudo pacman -S --needed clang cmake ninja pkgconf gtk3 gcc-libs
```

Flutter is not currently packaged in the enabled official Arch repositories.
One reproducible installation matching this project is:

```bash
mkdir -p "$HOME/development"
curl -L --fail \
  -o /tmp/flutter_linux_3.44.6-stable.tar.xz \
  https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.44.6-stable.tar.xz
tar -xJf /tmp/flutter_linux_3.44.6-stable.tar.xz -C "$HOME/development"
export PATH="$HOME/development/flutter/bin:$PATH"
flutter --version
flutter config --enable-linux-desktop
flutter doctor -v
```

Add the `export PATH=...` line to your shell profile after verifying the path.
The Flutter archive includes the matching Dart SDK; installing Arch's separate
`dart` package is unnecessary for this project.

For Android, install Java 17, `adb`, and the utility used to unpack Google's
command-line tools:

```bash
sudo pacman -S --needed jdk17-openjdk android-tools unzip
```

Install the API and native-build components required by Flutter 3.44.6 into a
persistent per-user Android SDK. Skip the download/unzip portion if Android
Studio has already installed its SDK there:

```bash
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin"

mkdir -p "$ANDROID_HOME/cmdline-tools" /tmp/wordle-drawer-android-tools
curl -L --fail \
  -o /tmp/wordle-drawer-commandlinetools.zip \
  https://dl.google.com/android/repository/commandlinetools-linux-14742923_latest.zip
unzip /tmp/wordle-drawer-commandlinetools.zip \
  -d /tmp/wordle-drawer-android-tools
mv /tmp/wordle-drawer-android-tools/cmdline-tools \
  "$ANDROID_HOME/cmdline-tools/latest"

yes | sdkmanager --licenses
sdkmanager 'platform-tools' 'platforms;android-36' \
  'build-tools;36.0.0' 'ndk;28.2.13676358' 'cmake;3.22.1'
flutter config --android-sdk="$ANDROID_HOME"
flutter config --jdk-dir="$JAVA_HOME"
flutter doctor --android-licenses
flutter doctor -v
```

The setup block assumes `cmdline-tools/latest` does not already exist. If it
does, use the existing Android Studio installation instead of overwriting it.
Persist the four `export` lines in your shell profile if you use this manual
layout.

Flutter officially CI-tests specific Debian/Ubuntu releases rather than Arch,
but the Linux runner uses the same documented GTK 3/CMake toolchain and builds
natively on a current Arch installation.

## Get dependencies, analyze, and test

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool 2>/dev/null || \
  dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Android

Connect a USB phone after enabling Developer options and USB debugging. Confirm
the RSA prompt on the phone, then run:

```bash
flutter pub get
adb devices -l
flutter devices
flutter run -d <android-device-id>
```

Alternatively, install a built debug APK directly:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

For an emulator created in Android Studio's Device Manager, start it and use
the ID reported by `flutter devices`. A command-line-only setup can install an
image and create an AVD as follows (hardware virtualization must be enabled):

```bash
sdkmanager 'emulator' 'system-images;android-36;google_apis;x86_64'
echo no | avdmanager create avd \
  --name wordle_api_36 \
  --package 'system-images;android-36;google_apis;x86_64'
flutter emulators --launch wordle_api_36
flutter devices
flutter run -d <emulator-device-id>
```

Build debug and release APKs:

```bash
flutter build apk --debug
flutter build apk --release
```

The APKs are written to:

```text
build/app/outputs/flutter-apk/app-debug.apk
build/app/outputs/flutter-apk/app-release.apk
```

The checked-in project uses Flutter's generated debug signing configuration so
local release-mode builds work. Configure a private upload keystore before
publishing to an app store.

## Linux desktop (including Arch Linux)

Enable Linux desktop support if it is not already enabled, then run:

```bash
flutter config --enable-linux-desktop
flutter pub get
flutter run -d linux
```

Create debug and release bundles:

```bash
flutter build linux --debug
flutter build linux --release
```

On this x64 machine, the generated executables are:

```bash
./build/linux/x64/debug/bundle/wordle_drawer
./build/linux/x64/release/bundle/wordle_drawer
```

The normal Linux output is the executable **plus** its neighboring `data/` and
`lib/` directories under `build/linux/<architecture>/release/bundle/`. Distribute
the entire bundle; the executable is not a standalone binary.

## Optional AppImage

Install `appimagetool` (for example, the `appimagetool-bin` AUR package), then:

```bash
tool/build_appimage.sh
```

The helper first creates a normal Linux release, assembles an AppDir, and writes
`build/appimage/Wordle_Drawer-<architecture>.AppImage`. AppImage tooling is not
needed for regular Linux builds and is deliberately not part of Flutter package
resolution.

## Known limitations

- Candidate coverage approximates Wordle acceptance; an obscure pattern might
  be reported impossible even if a word accepted by today's NYT game exists.
- Arch Linux works through Flutter's generic Linux desktop support but is not an
  officially listed Flutter CI-tested distribution.
- The July 19, 2026 audit found no connected Android phone and no installed AVD,
  so APK compilation was verified but installation/launch on Android hardware
  was not.
- Store-ready Android signing and store metadata are intentionally left to the
  publisher because those require private credentials and account-specific data.
