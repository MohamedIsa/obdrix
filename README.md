# OBDrix

Production-clean, Android-first Flutter OBD-II car diagnostic application targeting **ELM327 v1.5 Classic Bluetooth (SPP / RFCOMM)** adapters, featuring a built-in **Demo Simulator Mode**, live telemetry dashboard, DTC diagnostics, GitHub Actions CI/CD, and Shorebird OTA updates.

## Features

- **Classic Bluetooth SPP Transport (`Elm327BluetoothClient`):** Connects via `flutter_bluetooth_classic_serial` over RFCOMM (`00001101-0000-1000-8000-00805F9B34FB`) with Android 12+ (`BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` with `neverForLocation`) and Android ≤ 11 (`BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION`) runtime permissions.
- **Strict ELM327 Serial Framing:**
  - Every command is ASCII-encoded and terminated with `\r` (never `\n`).
  - Arbitrary incoming stream chunks are buffered until the `>` prompt arrives (no fixed `Future.delayed` sleeps).
  - Strict FIFO `Completer` command queue (one in-flight command at a time) with per-command timeouts and typed error handling for `NO DATA`, `UNABLE TO CONNECT`, `BUS INIT: ...ERROR`, and `TIMEOUT?`.
  - Runs `ATZ` → `ATE0` → `ATL0` → `ATS0` → `ATSP0` (or `ATSP6` / `ATSP4` override) on connect.
- **Demo Simulator Mode (`MockElm327Client`):** Simulates `OBDII` with realistic fluctuating RPM, speed, coolant temp, `12.8V` (KOEO) / `14.2V` (engine running) battery voltage, and sample stored/pending DTCs.
- **Live Dashboard:** Sequential Mode `01` & `ATRV` polling for RPM (`010C`), Speed (`010D`), Coolant Temp (`0105`), Battery Voltage (`ATRV`), Engine Load (`0104`), Throttle Position (`0111`), Intake Air Temp (`010F`), and Short/Long-Term Fuel Trim (`0106`, `0107`).
- **Diagnostics (DTC):** Scans stored (`03`) and pending (`07`) fault codes across `P`, `C`, `B`, and `U` categories and clears codes (`04`) behind a confirmation dialog.
- **Beginner Tutorial & Bilingual UI:** Includes an in-app Quick Start Guide and [docs/TUTORIAL.md](docs/TUTORIAL.md), with full English and Arabic (RTL) localization.

## Local Development & Testing

```bash
flutter pub get
flutter analyze
flutter test
```

## Shorebird OTA & GitHub Actions Setup

### 1. Initialize Shorebird

1. Install the Shorebird CLI if not already installed:
   ```bash
   curl --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/shorebirdtech/install/main/install.sh -sSf | bash
   ```
2. Log in to Shorebird and initialize the project (this repo already includes a configured `shorebird.yaml`; re-run `shorebird init` if linking to your own Shorebird organization/app):
   ```bash
   shorebird login
   shorebird init
   ```
3. Ensure `shorebird.yaml` is committed to Git and listed under `flutter.assets` in `pubspec.yaml`.

### 2. Create a Shorebird Service Account API Key (`SHOREBIRD_TOKEN`)

`shorebird login:ci` has been replaced by Shorebird Console Service Account API keys:

1. Open the [Shorebird Console](https://console.shorebird.dev/) and sign in.
2. Open your organization's **Settings → Service Accounts** and click **Create service account** (e.g., `GitHub Actions`, with the **Developer** role).
3. Under the service account's **API Keys** section, click **Create key**, choose a name and expiration, and copy the key immediately (it is shown only once).
4. In your GitHub repository, open **Settings → Secrets and variables → Actions → New repository secret**:
   - **Name:** `SHOREBIRD_TOKEN`
   - **Value:** `<your Shorebird service account API key>`

### 3. Configure Android Release Signing for CI Builds

Release APKs and Shorebird patches must be signed with a consistent release keystore (never commit `.jks` or `key.properties` to Git):

1. Generate an Android upload/release keystore locally:
   ```bash
   keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias obdrix
   ```
2. Base64-encode the keystore for GitHub Actions:
   ```bash
   base64 -w 0 release.jks
   ```
3. Add the following **GitHub Actions Repository Secrets**:
   - `ANDROID_KEYSTORE_BASE64`: Base64 output from step 2
   - `ANDROID_KEYSTORE_PASSWORD`: Keystore password (`storePassword`)
   - `ANDROID_KEY_ALIAS`: Key alias (e.g. `obdrix`)
   - `KEY_PASSWORD`: Key password (`keyPassword`)

`android/app/build.gradle.kts` automatically loads `android/key.properties` during release builds when present, and `.github/workflows/shorebird.yml` decodes the secrets into `android/app/release.jks` and `android/key.properties` during CI runs.

### 4. CI/CD Workflow Triggers (`.github/workflows/shorebird.yml`)

- **`verify` (pushes to `main`, `v*.*.*` tags, PRs, & manual runs):** Runs `flutter pub get`, `flutter analyze`, and `flutter test`.
- **`shorebird-release` (manual **Run workflow** with `action: release`, or pushing a `v*.*.*` tag):** Runs `shorebird release android --artifact=apk` using Temurin Java 17 and uploads the generated APK as a GitHub Actions artifact.
- **`shorebird-patch` (manual **Run workflow** with `action: patch`):** Runs `shorebird patch android` against the chosen `release_version` (`latest` by default) and `track` (`stable` by default) to push OTA Dart patches to installed devices.
