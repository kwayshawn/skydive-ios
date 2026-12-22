# Building Skydive when a GitHub Mac is unavailable

This is the experimental WireGuard branch. To build again, select **Actions → Validate cell-use → Run workflow** and switch the branch to `experimental/wireguard`. The default `main` branch continues to build the original app. The Linux `core` job checks Swift code. Only `ios-build` produces an iPhone archive.

If `ios-build` reports “The job was not acquired by Runner of type hosted” with no steps, GitHub did not assign a Mac. A timeout adjustment inside the job cannot change this. This checkout needs Xcode 27 and Swift 6.4. The fallback below uses a separate provider's Mac.

## Independent build on Codemagic

1. Open [Codemagic](https://codemagic.io/apps) and use a personal account with available free M2 minutes. Leave billing off if you want to avoid charges.
2. Choose **Add application**. Select only this fork (`kwayshawn/skydive-ios`) or use its public HTTPS Git URL if offered. Select **iOS App** and use `codemagic.yaml` on the `experimental/wireguard` branch.
3. Select **Check for configuration file** if prompted. Choose **Start new build**, select `experimental/wireguard` and **Skydive WireGuard unsigned IPA**, then start the build. No webhook, Apple credentials, signing keys or ChatGPT login are needed to build.
4. Check that the build and archive verification succeeded. In the successful build's artifacts, download `skydive-wireguard-unsigned.ipa`. An archive from a failed build may be incomplete.

The workflow runs only on request. It uses an M2 Mac with Xcode 27.1 and caps build time at 60 minutes. Queue times depend on the provider. If that image retires, select another supported 27.x release in `codemagic.yaml`.

## What this produces

Both build paths produce an **unsigned** IPA. It cannot be installed by tapping the file. The app and its Live Activity extension still need to be signed. The WireGuard app handles the VPN separately. Follow the [experiment instructions](../README.md). Keep signing material and SkyDive.conf out of the repository and build artifacts.
