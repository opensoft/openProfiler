# openProfiler

A full LLM profile manager. openProfiler is a local-first desktop application
for discovering and activating isolated LLM profiles owned by the current user.
Its current provider integrations support Codex and Claude.

openProfiler does not create accounts or store a second credential
database. It relies on profile directories created by
[openBenches](https://github.com/opensoft/openBenches) or another compatible
setup, then makes one of those local credentials active in the provider's
standard user home.

## Release plan

The [v0.3.0 Windows prerelease](https://github.com/opensoft/openProfiler/releases/tag/v0.3.0)
shipped on 19 December 2026 UTC. The [release record](https://github.com/opensoft/openProfiler-spec/blob/b5151aa20d291cfc33417e540f453f9f60345493/releases/v0.3.0.md)
includes the installer checksums, two-company catalog checks and rollback results.

To review approved profiles, configure a dedicated
catalog client and managed roots using the [desktop setup guide](https://github.com/opensoft/openProfiler-code/blob/579301327a219e8f071950ce8a8e4f4e3f108fad/README.md#company-profile-catalog-in-v030).
Select **Browse company profiles**, sign in to the catalog, select the
profiles and choose **Review import**. Only **Apply import** commits profile
metadata. New entries still need verified credentials. Hosted vault access is next on the
[roadmap through v1.0](https://github.com/opensoft/openProfiler-spec/blob/b5151aa20d291cfc33417e540f453f9f60345493/releases/README.md).

The [v0.2.0 Windows MVP prerelease](https://github.com/opensoft/openProfiler/releases/tag/v0.2.0)
shipped on 19 December 2026 UTC. A company operator can pause or reactivate
an account once for participating desktops, Hermes, Medx and Ledger.
See the [signed downloads and acceptance record](https://github.com/opensoft/openProfiler-spec/blob/fe39fb7deab503daadf5ef5dcedfb459218490a4/releases/v0.2.0.md)
and [shared status evidence](https://github.com/opensoft/openProfiler-spec/blob/fe39fb7deab503daadf5ef5dcedfb459218490a4/specs/002-shared-account-status/tasks.md).

## Get started

Clone the [openRepoShape](https://github.com/opensoft/openRepoShape) Triad from this repository.

```sh
git clone --recurse-submodules https://github.com/opensoft/openProfiler.git
cd openProfiler
make bootstrap
make validate
```

[project.yaml](project.yaml) identifies the repositories. The assembly records the exact pair of revisions in the [spec](contracts/spec-pin.yaml) and [code](contracts/code-pin.yaml) pins.

- [openProfiler-spec](https://github.com/opensoft/openProfiler-spec) at `spec/` holds requirements, contracts, decisions and acceptance criteria.
- [openProfiler-code](https://github.com/opensoft/openProfiler-code) at `code/` holds the desktop app, hosted account status service, credential broker, tests and application CI.
- [openProfiler](https://github.com/opensoft/openProfiler) retains the full project history, issues, tags, Windows workflows and releases.

On a clean existing checkout, update `main` with `git pull --ff-only`,
then run `git submodule update --init --recursive` and `make bootstrap`.
If you have local edits, untracked work or open feature branches, save them
first. Keep the original checkout while you port changes into the appropriate
repository. The extracted commits have new IDs. The original commits remain
available here.

## Restore the QA usage publisher

The trusted publishing workstation uses a separate [task installer and recovery guide](https://github.com/opensoft/openProfiler-code/blob/0ba319e651115d5f13a99cc8ba87c198d3a3e343/integrations/usage-publisher.md).
The desktop installer leaves this machine-specific task alone. Keep the operator settings,
approved collector and private inventory outside the checkout.

To export the installer from this assembly's exact code revision, run this command from
the root of a recursive checkout. It includes only the public tools and guide.

```sh
git -C code archive --format=zip --output=../usage-publisher.zip \
  "$(git rev-parse HEAD:code):integrations" Install-UsageTask.ps1 \
  usage_runner.py codex_usage.py codex_enrollment.py usage-publisher.md
```

## The lockstep invariant

For each merged leg change, update its submodule commit, the `commit` and
`digests.tree_sha256` in `contracts/<role>-pin.yaml`, and any workflow references
to that leg in one assembly commit. Run `make validate` with both submodules
checked out. See [contributing](CONTRIBUTING.md) and the
[pin rules](AGENTS-shape.md). The Windows jobs build the pinned `code/` checkout.

## Current scope

- Discover Codex profiles under `~/.chatgpt-profiles/profiles`.
- Discover Claude profiles under `~/.claude-profiles/profiles`.
- Read optional openBenches manifests, with legacy workBenches fallback, and
  `.profile.json` metadata.
- Find credential-bearing profile directories even when no manifest exists.
- Show provider, profile name, declared identity, family, aliases, source, and
  readiness.
- Activate Codex by atomically replacing `~/.codex/auth.json`.
- Activate Claude by atomically replacing `~/.claude/.credentials.json`.
- On Windows, switch a reusable file-based ChatGPT login in the combined GPT
  desktop app after closing it, then relaunch it with rollback available.
- Record only non-secret active-profile metadata in
  `.openprofiler-active.json`.

Existing Codex or Claude processes may cache their login. Close and reopen the
provider app after CLI activation. openProfiler can manage the combined Windows
GPT/Codex desktop app's supported file credential, but it does not switch
browser sessions or Claude consumer-app session stores.

## Windows GPT app

Run the native Windows build of openProfiler to enable **Use in GPT app**.
When the combined ChatGPT/Codex desktop app uses a complete file-based ChatGPT
credential at `%USERPROFILE%\.codex\auth.json`, openProfiler:

1. asks every packaged ChatGPT/Codex window to close and waits for its processes
   to stop;
2. saves the desktop app's latest refreshed credential back into every matching
   local profile;
3. creates a restricted rollback copy;
4. atomically installs the selected profile while preserving the destination
   Windows ACL;
5. verifies the selected non-secret account identity and relaunches the app.

After checking the account and workspace in the GPT app profile menu, select
**Keep this login** to remove the rollback copy or **Undo switch** to restore the
previous login.

Only complete reusable ChatGPT OAuth bundles are eligible. An access token by
itself, an API-key profile, and a partial credential are rejected. If
`cli_auth_credentials_store = "keyring"` is configured, or file-based storage
cannot be established, openProfiler refuses token injection and leaves the
supported logout/sign-in flow in control. See the official
[Codex authentication guide](https://learn.chatgpt.com/docs/auth) for the
supported credential-store modes.

On Windows, when the provider's profile store is absent from `%USERPROFILE%`,
openProfiler enumerates registered WSL distributions and discovers exactly one
Codex or Claude store through distro-specific `\\wsl.localhost` or `\\wsl$`
paths. Set the profile-store environment variables below when more than one WSL
store exists.

## Shared company account status

Deploy the hosted service and configure a company sign-in and account bindings to share account status with other desktops and workloads. See [hosted account status setup](https://github.com/opensoft/openProfiler-code/blob/main/crates/open-profiler-account-status/README.md).

## Credential broker

`openprofiler-broker` is a separate command-line surface that holds long-lived
model-provider credentials in openProfiler's custody and mints short-lived,
scoped tokens for another program to use. It does not touch profile discovery
or activation, and profile activation does not touch it.

It is deliberately **not** a proxy. A consumer asks for a token, calls the
provider with that token directly, and the broker is out of the request path.

```bash
printf '%s' "$PROVIDER_KEY" | openprofiler-broker intake \
  --binding anthropic-default --provider anthropic --auth-kind api_key \
  --approved-by "you@example.com" --lifetime-seconds 300
# {"kind":"openprofiler_broker_intake","reference":"opref-…", …}

openprofiler-broker mint --reference opref-… --scope messages:write
# {"kind":"openprofiler_broker_mint","token":"…","expires_at":"…","audit_ref":"opaud-…", …}

openprofiler-broker list
openprofiler-broker revoke --reference opref-…
```

- A secret is read from standard input, never from argv, and is written to one
  mode-`0600` custody file under a mode-`0700` root — nowhere else.
- Every intake, mint and revocation appends a non-secret audit record carrying
  `issued_by`, `approved_by`, `expires_at` and `audit_ref`.
- The API-key path is implemented end to end. The OAuth path is declared and
  refuses honestly with exit code `5` until it is built.
- Custody store: `OPENPROFILER_BROKER_HOME`, defaulting to
  `~/.openprofiler/broker`.

**What a minted token carries — stated plainly.** A minted token is
provider-native in both auth kinds. For an API key that means the mint returns
the stored key itself: no provider mechanism exists to shorten a plain API
key's life, so the declared `expires_at` is broker bookkeeping the consumer
honors rather than an expiry the provider enforces, and each mint says so in an
`enforcement` field. For OAuth it means a provider-issued access token that is
genuinely short-lived.

The full declaration — every subcommand, argv shape, stdin and stdout contract,
exit code, the audit record, the staged OAuth flow, and the consumer binding
template — is [`docs/broker-cli.md`](https://github.com/opensoft/openProfiler-spec/blob/main/docs/broker-cli.md).

## Discovery

The default stores work on Linux, macOS, and Windows because they are resolved
relative to the current user's home directory.

| Provider | Manifest                                     | Profile store         | Active home |
| -------- | -------------------------------------------- | --------------------- | ----------- |
| Codex    | `~/.config/openbenches/openai-profiles.json` | `~/.chatgpt-profiles` | `~/.codex`  |
| Claude   | `~/.config/openbenches/claude-profiles.json` | `~/.claude-profiles`  | `~/.claude` |

For each provider, openProfiler selects only one manifest. It prefers
`openbenches` when both files exist, uses `workbenches` when only the legacy
file exists, and defaults to `openbenches` when neither exists. Native and
Windows WSL discovery use the same selection, and explicit manifest overrides
take precedence over both locations.

Environment overrides:

| Purpose       | Codex                                                    | Claude                            |
| ------------- | -------------------------------------------------------- | --------------------------------- |
| Manifest      | `CODEX_PROFILES_MANIFEST` or `CHATGPT_PROFILES_MANIFEST` | `CLAUDE_PROFILES_MANIFEST`        |
| Profile store | `CODEX_PROFILES_HOME` or `CHATGPT_PROFILES_HOME`         | `CLAUDE_PROFILES_HOME`            |
| Active home   | `OPENPROFILER_CODEX_ACTIVE_HOME`                         | `OPENPROFILER_CLAUDE_ACTIVE_HOME` |

Windows desktop overrides:

| Purpose             | Variable                            |
| ------------------- | ----------------------------------- |
| Desktop Codex home  | `OPENPROFILER_CODEX_DESKTOP_HOME`   |
| Packaged GPT app ID | `OPENPROFILER_CODEX_DESKTOP_APP_ID` |

Manifest metadata takes precedence, followed by `.profile.json`, then a
credential-bearing profile directory. A malformed provider manifest is reported
without hiding valid profiles from the other provider.

The deprecated `PROFILE_SWITCHER_CODEX_ACTIVE_HOME` and
`PROFILE_SWITCHER_CLAUDE_ACTIVE_HOME` aliases remain available for compatibility.
openProfiler also recognizes the legacy `.profile-switcher-active.json` marker,
but all new activations write `.openprofiler-active.json`.

## Security model

- Profile metadata and credentials remain on the local device.
- Credential contents are never returned to the webview, logged, displayed, or
  sent over the network.
- Activation copies the selected credential through a mode-`0600` temporary file
  and atomically replaces the provider's active credential.
- Windows desktop replacement preserves the destination ACL and retains one
  restricted rollback copy until the user keeps or undoes the switch.
- Profile paths must stay beneath their configured profile root.
- Symlinked active homes and credential targets are rejected.
- The Tauri webview receives only purpose-built inventory, activation, desktop
  status, confirmation, and rollback commands.
- There is no generic shell, filesystem, network, dialog, or updater permission.

Treat all provider credential files as passwords. Never commit, paste, export,
or share them.

## Development

Prerequisites:

- Rust 1.88 or newer
- Node.js 22
- pnpm 11
- Tauri 2 system dependencies for your platform

```bash
cd code
pnpm install --frozen-lockfile
pnpm test
pnpm build
cargo test -p opensoft-open-profiler-core
cargo clippy -p opensoft-open-profiler-core --all-targets -- -D warnings
cargo test -p opensoft-open-profiler-broker
cargo clippy -p opensoft-open-profiler-broker --all-targets -- -D warnings
pnpm tauri dev
```

The repository includes a Tauri shell, React frontend, isolated Rust core, the
credential-broker CLI, cross-platform icons, CI, Dependabot, security policy,
and contribution guide.

## Windows installer

The [Windows QA Signing workflow](.github/workflows/windows-qa-signing.yml) builds the pinned executable and signs eligible builds on assembly `main` in the `windows-qa-signing` environment.

The workflow sets the MSI and NSIS bundle markers before signing each copy.
A separate job without signing privileges extracts both packages and verifies
the embedded executables against the signed inputs.
The protected identity then signs and verifies both installers. Download the
`openprofiler-windows-qa-installers-*` artifact for NSIS, MSI and the receipt
with the assembly revision and SHA-256 hashes. Verify installer signatures and
compare the installed executable with its own installer’s `payload_sha256`. Signed QA artifacts expire
after 14 days and do not publish a release.

### Publish the accepted Windows installers

The [Windows Release](.github/workflows/windows-release.yml) workflow keeps
packaging checks separate from publication. A pull request or manual run with
empty inputs builds unsigned test artifacts. This process applies only to commits containing
the promotion workflow and verifier. Before tagging, inspect
`git show <commit>:.github/workflows/windows-release.yml`. Never tag a legacy
candidate such as `57bd031` for this release. Its workflow would automatically
publish unsigned builds on tag push.

1. Run Windows QA Signing on the assembly's main commit. Collect the two
   installed payload hashes, installer signatures and the SHA-256 of the
   original `installer-receipt.json` in the release record.
2. Complete the [MVP acceptance checklist](spec/releases/v0.2.0.md) and record
   release owner approval. Keep the previous release and the service rollback
   procedure available. If the signed artifacts expire, sign and qualify the
   replacement before continuing.
3. Tag the exact signed assembly commit with `v` and the application version.
   Dispatch Windows Release on that tag with `signing_run` and
   `receipt_sha256` from the approved record. The job verifies the source run,
   receipt, signatures, timestamps and both installer hashes. It creates a
   GitHub prerelease with the signed per-user setup executable, MSI and receipt.
   It never replaces assets on an existing release.
4. Download all three files into an empty folder and run
   `scripts/verify-windows-release.ps1` with the folder, receipt digest, full
   revision, run ID, attempt and version from the acceptance record. If the
   check fails, stop distribution and use the last verified release.

## Compatible metadata

openProfiler recognizes openBenches and legacy workBenches version 1 manifests:

```json
{
  "version": 1,
  "profiles": [
    {
      "name": "work",
      "profilePath": "company/work",
      "family": "company",
      "email": "developer@example.com",
      "aliases": ["office"]
    }
  ]
}
```

Only `name` is required. `profilePath` defaults to `name`; absent family and
identity metadata are displayed as local or undeclared.

## Project origin

This is an independent Apache-2.0 implementation built around public provider
configuration behavior and workBenches profile conventions. No source code,
visual assets, text, or credential-handling implementation was copied from
`Lampese/codex-switcher`, whose repository did not declare a license when this
project was started.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
