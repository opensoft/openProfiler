## Summary

<!-- What changed and why? -->

## Validation

- [ ] `make validate` passed from the assembly with both submodules present
- [ ] Linked the relevant specification and implementation PRs and checked their pinned commits

For implementation changes, verify the following from `code/` or link the CI results.

- [ ] `pnpm test`
- [ ] `pnpm build`
- [ ] `cargo fmt --all --check`
- [ ] `cargo test -p opensoft-open-profiler-core`
- [ ] Credential values were not printed, logged, transmitted, or committed

## Security boundary

<!-- Describe any effect on profile discovery, credential metadata, commands, or Tauri permissions. -->
