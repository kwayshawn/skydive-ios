# Building Skydive when a GitHub Mac is unavailable

The normal GitHub build is **Actions → Validate cell-use → Run workflow** on `main`. The Linux `core` job checks Swift code. Only `ios-build` produces an iPhone archive.

If `ios-build` reports “The job was not acquired by Runner of type hosted” with no steps, GitHub did not assign a Mac. A timeout adjustment inside the job cannot change this. This checkout needs Xcode 27 and Swift 6.4. The fallback below uses a separate provider's Mac.

## Independent build on Codemagic

1. Open [Codemagic](https://codemagic.io/apps) and use a personal account with available free M2 minutes. Leave billing off if you want to avoid charges.
2. Choose **Add application**. Select only this fork (`kwayshawn/skydive-ios`) or use its public HTTPS Git URL if offered. Select **iOS App** and use `codemagic.yaml` on the `main` branch.
3. Select **Check for configuration file** if prompted. Choose **Start new build**, select `main` and **Skydive unsigned IPA**, then start the build. No webhook, Apple credentials, signing keys or ChatGPT login are needed to build.
4. Check that the build and archive verification succeeded. In the successful build's artifacts, download `cell-use-demo-unsigned.ipa`. An archive from a failed build may be incomplete.

The workflow runs only on request. It uses an M2 Mac with Xcode 27.1 and caps build time at 60 minutes. Queue times depend on the provider. If that image retires, select another supported 27.x release in `codemagic.yaml`.

## What this produces

Both build paths produce an **unsigned** IPA. It cannot be installed by tapping the file. The app and its extensions need compatible signing and provisioning, including the embedded Network Extension. Follow the [project setup](../README.md#build-for-iphone). Keep credentials, pairing files and signing material out of the repository and artifacts.
