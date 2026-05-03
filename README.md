# Android Studio aarch64 (arm64) Nix Flake

## What is this

This is a very quick & **dirty** nix flake for Android Studio, "assembled" for aarch64 Linux by merging the  x86-64 IDE archive with matching aarch64 (ARM64) binaries from IntelliJ IDEA Community Edition, the JetBrains Runtime (JBR), a custom Android SDK, and a custom Android NDK.

Credits go to:
- @HomuHomu833 for putting in a lot of effort to get the Android SDK and NDK working on ARM (https://github.com/HomuHomu833/android-sdk-custom, https://github.com/HomuHomu833/android-ndk-custom)
- @DesktopECHO for the script at https://gist.github.com/DesktopECHO/a35f0fb2cedbd699a8103b20dbd3c53f

## Why does this exist?

While JetBrains provides well working ARM64 builds for their IDEs, Google does not provide one for Android Studio. See the Google issue tracker for more information and updates: [https://issuetracker.google.com/issues/227219818](https://issuetracker.google.com/issues/227219818).

## Usage

Take this flake as input and use the packages it exports, e.g. a quick & dirty

```nix
environment.systemPackages = [
  inputs.android-studio-flake.packages.aarch64-linux.android-studio-aarch64
];
```

The package provides a desktop file, but manually invoking Android Studio is possible in the CLI with `android-studio` or `android-studio-non-fhs` (for an unwrapped environment).

To override the SDK/NDK in your shell, use:

```bash
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export ANDROID_NDK_HOME="$HOME/Android/Ndk/<whatever build number>"
```

And don't forget to add the following to your gradle.properties:
```gradle
android.aapt2FromMavenOverride=$ANDROID_SDK_ROOT/build-tools/<version>/aapt2
```
