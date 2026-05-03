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
android.aapt2FromMavenOverride=<absolute path to sdk>/build-tools/<version>/aapt2
```

### Initial setup

The initial setup requires a bit of messy imperative work because Android studio really wants a writable SDK location, but cannot actually download a working ARM64 SDK..

1. Create ~/Android/Sdk
2. Copy the SDK from the Nix store to ~/Android/Sdk, e.g. `cp -r /nix/store/2hpg92vd6mshikqgy096g2maawipzr3p-android-studio-aarch64-2025.2.1.8/lib/android-sdk/* ~/Android/Sdk`
3. Set the correct perms on ~/Android/Sdk, e.g. `chown <your user> -R ~/Android/Sdk` and `chmod 700 -R ~/Android/Sdk`
4. After creating a project, set aapt2 to the correct location in `gradle.properties`, e.g. `android.aapt2FromMavenOverride=/home/<your user>/Android/Sdk/build-tools/<version>/aapt2`

I am not sure if there is a better way to do step 4, as having this option set ruins multi-developer environments...
