# Cairn: build and release

Goal: push a tag, and a signed APK appears on the GitHub Releases page. Friends
download it on their phone and install it. No zip files, no building locally.

Workflow file: `.github/workflows/release-apk.yml`.

## Versioning

Tags follow `vMAJOR.MINOR.PATCH` with an optional suffix.

| Tag | Release type |
| --- | --- |
| `v0.1.0-alpha.1` | pre-release (alpha) |
| `v0.1.0-beta.1` | pre-release (beta) |
| `v0.1.0` | normal release |

- Tags containing `-alpha`, `-beta` or `-rc` are marked **Pre-release**
  automatically.
- The tag becomes the app's version name. The build number is the workflow's
  run number, so it always increases, and Android lets new APKs install over old
  ones.

## One-time setup

### 1. Create a signing key (once, keep it forever)

```
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload
```

- Back up `upload-keystore.jks` and its passwords somewhere safe (for example a
  password manager).
- **Never commit it.** `*.jks` and `key.properties` are in `.gitignore`.
- Why this matters: every update must be signed with the same key. If the key is
  lost or changes, friends must uninstall the app (losing local data) before
  they can install the next version. The default debug key differs on every CI
  runner, so do not ship debug-signed builds.

### 2. Add GitHub repository secrets

Repo, Settings, Secrets and variables, Actions, New repository secret.

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | output of `base64 -w0 upload-keystore.jks` (on macOS: `base64 -i upload-keystore.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | key password |
| `SUPABASE_URL` | project URL |
| `SUPABASE_ANON_KEY` | the public client key only (the `sb_publishable_...` key, or the legacy anon key) |

### 3. Wire signing into Gradle

In `android/app/build.gradle.kts`, load `android/key.properties` if it exists and
use it for the `release` build type. Local debug builds still work without it.

```kotlin
import java.io.FileInputStream
import java.util.Properties

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }
    buildTypes {
        release {
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}
```

If the project uses Groovy (`build.gradle`), translate the same logic.

### 4. Read config in Dart

```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
```

Locally run with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.

## Releasing

1. Make sure `main` is green (format, analyze, tests).
2. Test the build on a real device (add a task with a photo, mark it done, write
   a review, receive a reminder).
3. Tag and push:

```
git tag v0.1.0-alpha.1
git push origin v0.1.0-alpha.1
```

4. Watch the Actions tab. When it finishes, the release appears under
   **Releases** with `cairn-0.1.0-alpha.1.apk` attached and auto-generated notes.

A manual run (Actions, Release APK, Run workflow) builds the APK and keeps it as a
7-day workflow artifact instead of publishing a release. Useful for testing the
pipeline.

## Installing on a phone (for friends)

1. Open the repo's **Releases** page in the phone's browser.
2. Download the `.apk` from the newest release.
3. Open it. When Android asks, allow installs from that browser
   ("Install unknown apps").
4. To update, install the newer APK over the old one. Data is kept.

Private repo: only people with access can see Releases, and they must be logged
in to GitHub on their phone. Either add friends as collaborators, or make the
repo public (safe, because no secrets live in it).

## Build notes

- The workflow builds **arm64 only** (almost every phone since about 2017), which
  keeps the APK small. For an older 32-bit phone, remove the `--target-platform`
  line to build a universal APK.
- After the first successful build, pin the Flutter version in CI so builds are
  reproducible. Check the action versions and Java version against current
  Flutter requirements when upgrading.
- Never print secrets in the workflow logs. Never change the release workflow
  without being asked.

## Troubleshooting

| Symptom | Likely cause |
| --- | --- |
| "App not installed" over an older version | different signing key, or lower build number |
| Build fails at "Restore signing key" | secret missing or base64 value has line breaks |
| Release job skipped | the run was not started by a tag |
| App opens but cannot log in | `SUPABASE_URL` or `SUPABASE_ANON_KEY` secret wrong |
