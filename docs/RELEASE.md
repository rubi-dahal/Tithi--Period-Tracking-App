# Release builds

## The upload key
- **Keystore:** `C:\dev\tithi-keys\tithi-upload.jks` (PKCS12, RSA 4096, alias `upload`, valid for 10,000 days). It is **outside the repository on purpose.**
- **Passwords:** in `android/key.properties`, which git ignores, with a copy at `C:\dev\tithi-keys\key.properties.backup`.
- **Back up both files somewhere safe and offline** (for example an encrypted USB drive). Without them you can't publish updates under the same app identity. Google Play App Signing can reset a lost *upload* key, but only after a support request.
- **Never commit or share** `*.jks`, `*.keystore` or `key.properties`. `.gitignore` already blocks them.
- **No key on the machine:** if `android/key.properties` is missing, release builds fall back to the debug key, so they still build locally. Never upload those builds.

`android/key.properties` looks like this (with real values):
```
storeFile=C:/dev/tithi-keys/tithi-upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

## Building
```sh
export PATH="/c/dev/flutter/bin:$PATH"
export JAVA_HOME=/c/dev/jdk-17.0.21.1+2
export ANDROID_HOME=/c/Users/ASUS/AppData/Local/Android/Sdk

flutter build appbundle --release   # build/app/outputs/bundle/release/app-release.aab (for Play)
flutter build apk --release         # build/app/outputs/flutter-apk/app-release.apk (to install directly)
```

Check the signature:
```sh
$JAVA_HOME/bin/keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
```
The certificate owner should be `CN=Tithi, O=Tithi`.

## Installing over an older test build
Builds before 1.1.0 were signed with the debug key. Android refuses to update an app signed with a different key ("App not installed"). **Uninstall the old Tithi first, then install the new APK.** Uninstalling deletes the old test data, so make a backup first (Settings → Your data → Backup) and restore it after installing.

## Version
`version:` in `pubspec.yaml` is `name+code`. Raise the code for every upload. See [CHANGELOG.md](../CHANGELOG.md).
