# SaeOS developer tools

Install the SaeOS tools together with Nix flakes.

```sh
nix profile install github:sae-os/dev-tools
```

For a temporary shell with the tools, Git, Make and REUSE, run
`nix develop github:sae-os/dev-tools`.

| Package | Purpose |
| --- | --- |
| [mess](https://github.com/sae-os/mess) | Initialize and synchronize workspaces |
| [yolo](https://github.com/sae-os/yolo) | Plan and run integration suites |
| [goose](https://github.com/sae-os/goose) | Check architectural boundaries |
| [drama](https://github.com/sae-os/drama) | Build documentation |
| [ratconf](https://github.com/sae-os/ratconf) | Configure SaeOS and select Cargo features |

The x86-64 Linux bundle includes all five tools. AArch64 Linux includes
MESS, YOLO, GOOSE and Ratconf. DRAMA currently packages its core CLI for x86-64 Linux only.

To install one package, append its name. For example, run
`nix profile install github:sae-os/dev-tools#ratconf`. For YOLO workflows
that read MESS locks, install MESS alongside YOLO or use the bundle.

## Start a workspace

```sh
mess init https://github.com/sae-os/distribution.git saeos
cd saeos
mess validate --locked
mess sync
mess status --check
```

Use the distribution's own development shell to compile SaeOS.

## Maintain the bundle

Each upstream flake builds its own executable. Review changes to
`flake.lock` when updating a tool, then check the combined environment.

```sh
nix flake update mess
nix develop -c make check
nix flake check
nix build --no-link
```

The checks exercise the packaged CLIs, validate the same locked workspace
with MESS and YOLO, replay a GOOSE policy example, run Ratconf help and check REUSE compliance.

Licensed under AGPL-3.0-only.
