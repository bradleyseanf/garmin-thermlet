# Development

Install [Garmin’s SDK Manager](https://developer.garmin.com/connect-iq/sdk/) and Connect IQ 9.3.1. Download both Venu 4 profiles for quick local checks and every [listed watch](../devices.csv) for releases. Put the SDK's bin folder on PATH and use Java 17. Follow [Garmin's signing instructions](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/) to create your own key outside the checkout. Keep it private and back it up.

```sh
export GARMIN_KEY="/path/outside/the/repository/developer_key.der"
scripts/build.sh release
connectiq
scripts/build.sh test
scripts/build.sh run 41
```

Keep the simulator open and idle when starting tests. Run `scripts/build.sh run 45` for the larger watch. The release command writes both watch binaries to `bin/`. Use `scripts/build.sh package` to prepare an IQ file for store submission.

GitHub Actions checks the index against the manifests and compiles every listed model with minimal profiles based on [Garmin’s device reference](https://developer.garmin.com/connect-iq/articles/device-reference/). Test binaries and short-lived development downloads cover the two Venu 4 sizes. The runner creates a disposable key. Shipping builds use SDK Manager’s official profiles and an offline signing key.

For another model, use the device ID from `devices.csv` in place of `fr255s`. Run `monkeyc -f monkey.jungle -d fr255s -y "$GARMIN_KEY" -o bin/fr255s.prg -r -O 2z -l 3 -w` after creating `bin/`. Check the minimum API level, controls, memory limit and icon size when adding a target. Run the simulator on a small screen and a device with similar hardware.

The per-model ZIP is made from the signed programs inside the IQ package. It contains installation instructions, licenses and a checksum list. Debug information and the signing key stay off GitHub.

## Publish a signed build

Use Garmin’s official device profiles and your private key on your Mac. Set the new version in the manifest and keep the simulator open with no app running.

1. Run `python3 scripts/release.py prepare`. Review and commit `release/SHA256SUMS` with the changes. Push `dev` and wait for a passing build.
2. Run `python3 scripts/release.py stage /path/to/notes.md --before-main`. Both sizes run through the simulator tests. The signed programs are rebuilt and compared to the committed hashes. The GitHub draft contains the two Venu 4 programs and the watch archive for each listing, plus the checksums.
3. Fast-forward `main` to that same commit. A successful owner push publishes the signed draft automatically after the build passes. Existing tags are left alone.

The release job checks the owner, both branch heads, build records, version, draft author, uploaders, expected filenames and every downloaded byte against the committed checksums. Pull requests have no publishing rights. Store packages and the signing key stay on the Mac. Keep a secure offline backup of the key.

If you promoted first, run the same stage command without `--before-main` after both branch builds pass. If a draft already exists, check it before retrying **Publish watch release** on `main` with the saved draft ID and checksum. The workflow never replaces an existing release.

### Manual Connect IQ upload

For an automatic alternative using a dedicated private signing host, see [store CI setup](STORE_CI.md). It must be provisioned once before it can create store-ready IQ artifacts. The public GitHub runner still uses disposable development keys and never signs releases.

After the signed release passes, run `python3 -B scripts/store.py` on your Mac with the same SDK, device profiles and signing key. It rebuilds from the committed tree in a clean folder, compares the programs with the release checksums, and checks for private paths. The verified IQ files stay in `bin/store/vX.Y.Z/`. The command never submits anything.

Open the [Connect IQ developer dashboard](https://apps.garmin.com/developer/dashboard), choose the existing app and select **Upload New Version**. Check the version and signature before submitting. Each listing needs its own IQ file. GitHub Actions uses a temporary key for build checks and cannot publish to Garmin.

For documentation changes, check that the current version tag exists on GitHub. Leave manifests, checksums and tags unchanged. Push the documentation to `dev`, wait for a passing build and fast-forward `main` to the same commit. The publish job exits when it finds the existing tag.

## Ongoing checks

Dependabot groups GitHub Actions updates on Mondays. GitHub scans the workflow and Python tools with CodeQL. Garmin’s compiler checks Monkey C, which CodeQL does not analyze. Gitleaks scans the current tree and Git history. Automation uses short-lived job tokens. No publisher key is stored in GitHub.

## Artwork

The launcher and vector mark are original. Gabarito provides labels and Anybody supplies the display figures where used. The font sources come from [Google Fonts](https://github.com/google/fonts/tree/main/ofl) under the SIL Open Font License. See [licenses](../licenses). The asset folders hold native-resolution glyph atlases and icons. The product images use captures from the Garmin simulator.
