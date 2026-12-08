# crew-run

[![CI](https://github.com/goblinworkbench/crew-run/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/goblinworkbench/crew-run/actions/workflows/test.yml)

Run a command in a transient systemd user service with its own memory and
swap caps. Use it for builds, conversions, and other jobs that can grow
large enough to crowd out your other work.

## Install

On Linux, use Bash and an active systemd user manager with the cgroup v2
memory controller delegated to it. From this checkout, install the script
into a directory on your PATH.

```sh
install -Dm755 crew-run "$HOME/.local/bin/crew-run"
```

## Use

```sh
crew-run --mem 512M --name preview -- make -j2 preview
```

The working directory, PATH, and standard streams are passed through. Other
environment variables follow the systemd user manager's environment.
Programs that require a terminal should be run separately. The runner
waits for the service and returns its exit status. Sizes are bytes or
binary multiples with uppercase K, M, G, or T. Swap defaults to zero.
CPU and I/O weights are relative to other services at the same level.

The cap applies to one job and its inherited cgroup. Check controller
availability on your system before relying on enforcement. Running several
jobs can still add up to significant memory use.

## Test

Run `bash tests/test.sh` to test the CLI and systemd invocation without a
running user manager. On a system with the requirements above,
`bash tests/integration.sh` also checks the real memory cap and exit status.
