# Android APK Build & Signing Guide

This guide describes how to configure signing, customize app parameters, and build the Android APK for the **Repair CloudRegex** application.

---

## 1. How to Build the APK (Immediate / Fast)

To compile the application right away, use the standard Flutter build commands. By default, the application is configured to build using fallback debug signing if no keystore properties are supplied, meaning it works out of the box:

### Release APK
Builds a single release APK (which contains binaries for all architectures):
```bash
flutter build apk --release
```
* **Output Path**: `build/app/outputs/flutter-apk/app-release.apk`

### Split-per-ABI APK (Recommended for Distribution)
Builds smaller, individual APKs target-optimized for specific device architectures (`armeabi-v7a`, `arm64-v8a`, `x86_64`):
```bash
flutter build apk --split-per-abi
```
* **Output Path**: `build/app/outputs/flutter-apk/` (contains files like `app-armeabi-v7a-release.apk`, etc.)

---

## 2. Setting Up Release Signing (For Production/Play Store)

For official distribution or uploading to the Google Play Store, the APK must be signed with a secure, private keystore.

### Step A: Generate a Keystore
Run the following command to generate a new Java Keystore:

#### Windows (PowerShell):
```powershell
keytool -genkey -v -keystore android/app/upload-keystore.jks -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

#### macOS/Linux:
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Follow the prompts to enter a keystore password, your name, organizational details, and a key password.

> [!WARNING]
> Keep the generated keystore file (`upload-keystore.jks`) safe and **never commit it to public version control**. It is already added to `.gitignore`.

### Step B: Configure `key.properties`
Create a new file named `key.properties` in the `android/` directory (i.e., `android/key.properties`).
Add the following content, replacing the placeholder values with your keystore details:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=app/upload-keystore.jks
```

> [!NOTE]
> The build system has been configured to automatically detect `android/key.properties`. If it is present, it signs the release APK with your custom keys. If it is missing, it falls back to the default debug key so the build does not break.

---

## 3. Customizing App Identity & Launcher Icons

### Changing App Name
To change the display name of the application on the Android launcher:
1. Open `android/app/src/main/AndroidManifest.xml`.
2. Locate `android:label="Repair Admin"` on line 5.
3. Update the text to your desired app title.

### Updating Launcher Icons
To customize the app icon:
1. Replace the default icons in `android/app/src/main/res/` directories (e.g. `mipmap-hdpi`, `mipmap-xhdpi`, etc.).
2. Alternatively, you can use the automated `flutter_launcher_icons` package:
   - Add `flutter_launcher_icons` to `dev_dependencies` in `pubspec.yaml`.
   - Run `flutter pub run flutter_launcher_icons`.
