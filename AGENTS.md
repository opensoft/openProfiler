Read AGENTS-shape.md first — the rules of this repository's shape.

This is the assembly root of **openProfiler** (`openprofiler`): the repository an
engineer clones. It holds `project.yaml`, the pins and the gate, and it mounts
the two legs.

| role | repository | path |
|---|---|---|
| assembly | `opensoft/openProfiler` | `.` |
| spec | `opensoft/openProfiler-spec` | `spec/` |
| code | `opensoft/openProfiler-code` | `code/` |

Everything below this line is openProfiler's own. The shape wrote the block above
once and does not pin this file, so how this project is built, tested, reviewed
and released belongs here and nothing upstream will overwrite it.

Read SECURITY.md before changing any profile or credential handling. Run
`make validate` here. Run the application checks in `code/` as described in
CONTRIBUTING.md. The shared account status specification and broker contract
live in `spec/`. Keep the Windows signing environment and version tags in
this repository. Build the pinned code for both Windows workflows.
