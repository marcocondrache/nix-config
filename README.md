# Nix configuration

[![Built with Nix](https://img.shields.io/badge/Built_With-Nix-5277C3.svg?logo=nixos&labelColor=73C3D5)](https://nixos.org)

This repository contains my personal system configurations using [Nix Flakes](https://nixos.wiki/wiki/Flakes). It manages my macOS laptop, the NixOS VM that runs on it, an always-on NixOS VM at home, another in the cloud and a NixOS VM for work on Kubernetes through a modular, declarative approach with an emphasis on security and reproducibility.

## Overview

- [nix-darwin](https://github.com/nix-darwin/nix-darwin) configuration for my work MacBook (`xawed`)
- NixOS dev VM (`devbox`) running in VMPal on the MacBook, reached over SSH
- NixOS dev VM (`hivebox`) that stays on, running on my [home cluster](https://github.com/marcocondrache/home-ops)
- NixOS dev VM (`cloudbox`) that stays on, running on [Oracle Cloud](https://www.oracle.com/cloud/)
- NixOS image (`sandbox`, and `sandbox-arm` for aarch64) for any number of disposable dev VMs
- NixOS dev VM (`coderbox`) for work, built as a [KubeVirt](https://kubevirt.io) image
- [Determinate Nix](https://determinate.systems), configured through its nix-darwin module
- Encrypted secrets with [sops-nix](https://github.com/Mic92/sops-nix), decrypted on `devbox` with an age key generated on the VM
- [Dendritic](https://github.com/mightyiam/dendritic) layout on [flake-parts](https://flake.parts): every file under `modules/` is a flake-parts module, loaded with [import-tree](https://github.com/vic/import-tree)
- Weekly cleanup of old generations through a `nh clean` launchd daemon

## Repository structure

```
nix-config
├── flake.nix                 # Inputs; outputs come from import-tree ./modules
└── modules/
    ├── flake-parts.nix       # Systems, formatter, flake.modules
    ├── base/                 # The `base` aspect: every host and every user
    ├── features/             # Opt-in home-manager aspects, one per tool
    ├── hosts/<host>/         # flake.<os>Configurations.<host> and its system config
    └── users/<user>/         # Account, keys, secrets; <host>.nix is the user's home on that host
```

Each file contributes to `flake.modules.<class>.<aspect>`, where class is `nixos`, `darwin` or `homeManager`. Aspects with the same name merge across files, so a feature that spans classes (like `base/fish`) lives in one file. Hosts import system aspects; users import home-manager ones, and `homeManager.base` reaches every user through `home-manager.sharedModules`. Files and directories starting with `_` are not imported.

## Secrets management

A user's secrets live in `modules/users/<user>/secrets.yaml`, encrypted to both the **GPG** key on the **YubiKey** and that user's age key on `devbox` (recipients in `.sops.yaml`). Only `danfoss` has secrets today, so only it imports the `sops` feature. At activation, `sops-nix` decrypts them to `~/.secrets/<key>` using `~/.config/sops/age/keys.txt`. Reference a secret from home-manager with `config.sops.secrets."<key>".path`, or load it into a shell via `set -gx VAR (cat ~/.secrets/<key>)`.

To edit secrets:
```bash
nix shell nixpkgs#sops --command sops modules/users/danfoss/secrets.yaml
```

`git diff` shows secrets decrypted through the `sopsdiffer` driver configured in the git feature.

## Getting started

### Install Nix

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

### Quick start

```bash
# Clone and enter repository
git clone https://github.com/marcocondrache/nix-config.git && cd nix-config

# First activation, before nh is installed
sudo nix run nix-darwin -- switch --flake .#xawed

# Afterwards
nh darwin switch .#xawed
```

## NixOS VM

`devbox` is an aarch64 NixOS VM in [VMPal](https://vmpal.com) where development happens; macOS keeps the GUI apps. The YubiKey stays on the Mac: a launchd agent holds an `ssh devbox-gpg` connection open that forwards both the SSH agent and the gpg-agent extra socket, so `git push` and commit signing inside the VM still go through the YubiKey, whichever app started them. It logs to `~/Library/Logs/devbox-gpg.log`. The disk layout is declared with [disko](https://github.com/nix-community/disko) and installed with [nixos-anywhere](https://github.com/nix-community/nixos-anywhere).

### Bootstrap

1. On a new Mac, create the key used to log in to the VM and commit its public half, which becomes `authorized_keys` on the VM. Skip this when `~/.ssh/id_devbox` already exists:
   ```bash
   ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_devbox
   cp ~/.ssh/id_devbox.pub modules/users/marcocondrache/devbox.pub
   ```
2. Download the aarch64 minimal ISO from [nixos.org](https://nixos.org/download/#nixos-iso).
3. Install VMPal, then create a Linux VM named `devbox` from the ISO with 8 GB RAM, 6 cores and a 100 GB disk, set to start at login.
4. Boot it, then in the VM console set a temporary root password and note the IP:
   ```bash
   sudo passwd root
   ip -4 addr show
   ```
5. From the Mac, install (the build runs inside the VM):
   ```bash
   SSHPASS='<password>' nix run github:nix-community/nixos-anywhere -- \
     --env-password --build-on remote --flake .#devbox --target-host root@<ip>
   ```
6. Detach the ISO from the VM and boot it. Apply the Mac side once with `nh darwin switch .#xawed` (this also puts the `vmpal` CLI on the `PATH`), then `ssh devbox`.
7. Inside the VM, clone this repository to `~/Personal/nix-config`; from then on `nh os switch` rebuilds it.
8. A fresh install has no age key, so `danfoss`'s secrets fail to decrypt until you make one and re-encrypt to it. Generate the key as `danfoss`:
   ```bash
   ssh danfoss 'mkdir -p ~/.config/sops/age && nix shell nixpkgs#age --command age-keygen -o ~/.config/sops/age/keys.txt'
   ```
   Put the printed public key in the `&danfoss` entry of `.sops.yaml`, then re-encrypt on the Mac (the YubiKey decrypts) and rebuild:
   ```bash
   nix shell nixpkgs#sops --command sops updatekeys modules/users/danfoss/secrets.yaml
   ```

To deploy uncommitted changes straight from the Mac (evaluated locally, built on the VM):
```bash
nh os switch -H devbox --target-host devbox --build-host devbox -e passwordless
```

The `marcocondrache` and `danfoss` users each run a [Rex](https://superlogical.com) server on the VM as a systemd user service. This repository doesn't configure Rex on the Mac, so connecting to those servers from there is set up by hand.

They also each run a [T3 Code](https://t3.codes) server. T3 installs and updates it and owns its `t3code.service`; the `t3code` feature configures it through `~/.t3/service.env` and protects it when memory runs out. Changes to that file apply after `systemctl --user restart t3code`, which stops running agents.

## Always-on VM

`hivebox` is an x86_64 NixOS VM for work that has to continue while the Mac is asleep. It runs on a Talos node, and [home-ops](https://github.com/marcocondrache/home-ops/tree/main/talos#hivebox) declares its CPU, memory, disk and network. It shares the `dev-vm` feature with `devbox`, but only has the `marcocondrache` user, so no work credentials live there.

Every night at 04:40 it builds the latest `main` and reboots into it, even when nothing changed. This stops anything still running and undoes a switch to anything not merged yet. If the build fails, it stays up and tries again the next night. Starting `nixos-upgrade` by hand reboots it too. `journalctl -u nixos-upgrade` shows what happened.

Its root filesystem starts empty on every boot. Only `/nix`, `/home` and what features list under `environment.persistence` survive.

Nothing forwards the YubiKey to it. Commits are signed with an SSH key made on the VM, and Git pushes over HTTPS with the token that `gh` holds.

### Bootstrap

1. Create the VM as home-ops describes. Once it shows up in UniFi as `52:54:00:0a:00:0a`, reserve an address for it with the DNS name `hivebox.labx.internal` and reboot it.
2. In the VM console, set a temporary root password with `sudo passwd root`.
3. From the Mac, install (the build runs inside the VM):
   ```bash
   SSHPASS='<password>' nix run github:nix-community/nixos-anywhere -- \
     --env-password --build-on remote --flake .#hivebox --target-host root@hivebox.labx.internal
   ```
4. Apply the Mac side with `nh darwin switch .#xawed`, then `ssh hivebox`.
5. Inside the VM, make the signing key and add `~/.ssh/id_ed25519.pub` to GitHub as a **signing key**, not an authentication key:
   ```bash
   ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519
   ```
6. Create a [fine-grained token](https://github.com/settings/personal-access-tokens/new) for the repositories that agents may push to, with read and write access to contents and pull requests, and paste it into `gh auth login --with-token`.
7. Clone this repository to `~/Personal/nix-config`; from then on `nh os switch` rebuilds it.
8. Join the tailnet with `tailscale up` and open the link it prints. The login survives rebuilds and reboots. To keep the VM from dropping off when its key expires, disable key expiry for it in the [admin console](https://login.tailscale.com/admin/machines).

## Cloud VM

`cloudbox` is an aarch64 NixOS VM on an Ampere shape in Oracle Cloud. It's set up like `hivebox`: the same features and user, a root filesystem that starts empty on every boot, the same nightly rebuild and reboot, and commits signed with its own SSH key.

Only SSH, which accepts keys only, is open to the internet. The Mac reaches the VM by its [Tailscale](https://tailscale.com) name, and so does T3 Code, through `t3 pair --tailscale`.

### Bootstrap

1. In the Oracle Cloud console, create an instance with an Ampere shape such as `VM.Standard.A1.Flex` and the Ubuntu image. Give it a public IPv4 address and a boot volume of at least 100 GB, and paste `modules/users/marcocondrache/devbox.pub` as its SSH key. The subnet's security list has to allow TCP port 22, which the default one does.
2. Check that the boot volume is `/dev/sda`. If it isn't, change `disko.devices.disk.main.device` in `modules/hosts/cloudbox/default.nix`:
   ```bash
   ssh -o IdentityAgent=none -i ~/.ssh/id_devbox ubuntu@<ip> lsblk
   ```
3. From the Mac, install. This erases the boot volume, and the build runs inside the VM:
   ```bash
   nix run github:nix-community/nixos-anywhere -- \
     -i ~/.ssh/id_devbox --build-on remote --flake .#cloudbox --target-host ubuntu@<ip>
   ```
4. The VM has a new host key now, so remove the old one, then join the tailnet and open the link it prints. Disable key expiry for the VM in the [admin console](https://login.tailscale.com/admin/machines):
   ```bash
   ssh-keygen -R <ip>
   ssh -o IdentityAgent=none -i ~/.ssh/id_devbox marcocondrache@<ip> tailscale up
   ```
5. Apply the Mac side with `nh darwin switch .#xawed`, then `ssh cloudbox`. The Mac has to be on the same tailnet.
6. Set up the signing key, the GitHub token and the clone of this repository as in steps 5 to 7 for `hivebox`.

The nightly rebuild uses `main`, so merge changes to this host before 04:40 or they are undone.

If the VM doesn't come up, its boot messages are on the instance's serial console in the Oracle Cloud console.

## Disposable VMs

`sandbox` is one image that any number of VMs can boot from, on any host that takes a custom one. `sandbox-arm` is the same for aarch64. It has the same features and user as `hivebox`, but no nightly rebuild: to update a sandbox, replace it with one from a newer image. As on `hivebox`, the root filesystem starts empty on every boot, and `/home` and `/persist` last until the VM's disk is deleted.

Build it on a Linux machine with Nix and the same architecture as the VM. It uses KVM when there is one, and takes about five minutes on `hivebox`, which doesn't have it. This writes `sandbox.qcow2` to the current directory:
```bash
nix run .#sandbox-image
```

The VM needs UEFI firmware and a `virtio` disk of at least 10 GB, which the root filesystem grows to fill. Its name and Tailscale key come from cloud-init, through a NoCloud disk that has to stay attached, because both are applied on every boot:
```yaml
# meta-data
instance-id: sbx-foo
local-hostname: sbx-foo
```
```yaml
#cloud-config
# user-data
write_files:
  - path: /run/tailscale-auth-key
    permissions: "0600"
    content: tskey-auth-...
```

Use an [auth key](https://login.tailscale.com/admin/settings/keys) that is single-use and ephemeral, so the VM leaves the tailnet once it's gone. Without a key, the VM boots but doesn't join. Only `write_files` and the hostname are supported; other cloud-init modules are off.

Commits and pushes need the signing key and GitHub token from steps 5 and 6 for `hivebox`.

## Work VM on Kubernetes

`coderbox` is an x86_64 NixOS VM for work, meant to run on a Kubernetes cluster with [KubeVirt](https://kubevirt.io). It shares the `dev-vm` feature with the other VMs and only has the `danfoss` user, with the same home as on `devbox`. Nixpkgs' KubeVirt module provides the disk layout, the bootloader and the image, so it isn't installed with nixos-anywhere.

### Bootstrap

1. Build the image on an x86_64 Linux machine that has `/dev/kvm`. `hivebox` doesn't have it:
   ```bash
   nix build .#nixosConfigurations.coderbox.config.system.build.kubevirtImage
   ```
2. Upload the qcow2 file from `result/` to a persistent volume, for example with `virtctl image-upload`, and create a VM that boots from it through a `virtio` disk. The root filesystem grows to fill the volume on boot. Don't run the VM from a container disk, which loses every change when the VM restarts.
3. Log in as `danfoss` with `~/.ssh/id_devbox`.
4. Generate an age key as on `devbox`, add its public key to `.sops.yaml` next to the `&danfoss` one, then re-encrypt the secrets and push.
5. Rebuild once from GitHub to decrypt the secrets:
   ```bash
   sudo nixos-rebuild switch --flake github:marcocondrache/nix-config#coderbox
   ```
6. Clone this repository to `~/Personal/nix-config`; from then on `nh os switch` rebuilds it.

## Contributing

This configuration is shared as a reference for the **Nix** community. You can:
- **Learn**: Use it as inspiration for your own setup
- **Improve**: Suggest improvements through issues
- **Share**: Help others in the Nix community
- **Contribute**: Submit pull requests for bug fixes

## License

This configuration is provided under the **MIT License**. You are free to use, modify, and distribute it as you see fit.

## Acknowledgments

- The **NixOS** community for creating an amazing system
- The **Nix Darwin** team for macOS support
- The **Home Manager** project for user environment management
- [Misterio77's nix-config](https://github.com/Misterio77/nix-config) for being the main inspiration for this configuration
- All the FOSS projects that make this configuration possible
