# configs

Ansible playbooks that set up personal workstations. `ansible/master.yaml` runs them all.

## Configuration files

Files that playbooks install live in `ansible/configs/<app>/`, one directory per application. Keep them inside `ansible/`, because `run_check` mounts only that directory.

## Project layout

`system/home.yaml` clones each project to `~/Projects/<project>/master`. Every other directory next to `master` is a git worktree of it:

```
~/Projects/resume/
├── master/          # clone, on the master branch
└── resume-update/   # worktree, on feature/resume-update
```

To add one, run `git worktree add ../<name> -b <branch>` from `master/`.

The Obsidian notes are the exception: they are cloned straight to `~/Documents/obsidian`.

## Testing playbooks

Run quick tests directly on the host, not in a container. A quick test is one that changes nothing on the system, such as `ansible-playbook --syntax-check` or trying a single task against a scratch file.

Anything that actually applies a playbook goes in a disposable Docker container, never against the host. `master.yaml` ends by scheduling a reboot.

The containers use the `ansible-test` image. Build it from the repo root if it is missing:

```sh
docker build -t ansible-test .
```

### One playbook

This is what CI runs (`.gitea/workflows/ansible-checks.yaml`). Run it from `ansible/`:

```sh
python3 scripts/run_check --playbook development/rust.yaml
```

### Rust and Alacritty

`run_check` cannot test `system/de/alacritty.yaml`: it runs a single playbook, but that one needs cargo from `rust.yaml` in the same container. Run this from the repo root instead:

```sh
docker run --rm --tmpfs /tmp:exec,size=512m -v "$PWD:/repo:ro" -w /repo/ansible ansible-test bash -c '
  apt-get update -qq && apt-get install -y -qq git >/dev/null &&
  ansible-playbook -i localhost, -c local -e ansible_user=root -e user_home=/root \
    development/rust.yaml system/de/alacritty.yaml &&
  alacritty --version && df -h /tmp && du -sh /var/tmp/*'
```

- The 512 MB `/tmp` is there to catch large builds writing artifacts to it (Alacritty needs about 700 MB). Smaller builds could still fit, so check the `df` and `du` output too.
- The image has no `git`; in `master.yaml`, `cli_tools.yaml` installs it first.

## Rust builds

Clone to `/tmp`, but set `CARGO_TARGET_DIR` to `/var/tmp/<name>-target` on every `cargo build` and `cargo install` task, because `/tmp` can be small.
