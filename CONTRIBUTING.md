# Contributing

Changes must preserve the credential boundary described in
[SECURITY.md](SECURITY.md).

Start with the [recursive checkout](README.md#get-started). Use a branch
in the repository that owns the files. Make specification changes in `spec/`
and application changes in `code/`. Open a pull request for each changed
repository. Once the leg PRs merge, advance the assembly in
[one commit](README.md#the-lockstep-invariant) and run `make validate`
from the assembly root.

Run the application checks in the implementation repository. The commands below start at the assembly root.

```bash
cd code
pnpm install --frozen-lockfile
pnpm test
pnpm build
cargo fmt --all --check
cargo test -p opensoft-open-profiler-core
cargo clippy -p opensoft-open-profiler-core --all-targets -- -D warnings
cargo test -p opensoft-open-profiler-broker
cargo clippy -p opensoft-open-profiler-broker --all-targets -- -D warnings
```

Changes to the credential broker must also preserve its declared CLI surface in
[spec/docs/broker-cli.md](https://github.com/opensoft/openProfiler-spec/blob/main/docs/broker-cli.md), which a consumer's stored binding is
written against. Update the declaration in the linked specification PR and advance both pins together.

Do not add copied source, visual assets, text, or branding from projects that
do not grant an applicable license.
