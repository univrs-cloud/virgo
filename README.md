Tool used to create virgoOS installer images.

Builds a Debian 13 Trixie hybrid ISO using live-build. Write the ISO to a USB
stick, boot the server, and select **Install**. Debian Installer copies the
prepared system to the selected drive and installs GRUB; no packages are
downloaded or installed during the install. Drive selection and erase
confirmation remain interactive.

The ISO supports BIOS and UEFI boot with **Secure Boot disabled**. The bundled
ZFS module is not signed by a key trusted by the server firmware.

## Dependencies

Build on an AMD64 machine or VM running Debian 13 or Ubuntu, with root access,
internet access, and at least 30 GB of free space on a Linux filesystem.

The build tools are listed in `depends`, one per line, as
`<tool>[:<debian-package>]`. Entries that start with `/` are checked as files
instead of commands.

Install them all with:

```bash
apt install $(cut -d: -f2 depends | sort -u)
```

`build.sh` checks them before building and prints anything missing.

### Hosts other than Debian 13

Ubuntu packages an older fork of live-build, which rejects options `build.sh`
passes to `lb config` (`--image-name`, `--updates`, `--bootloaders`,
`--uefi-secure-boot`). Install the Debian 13 package over it; it is
`Architecture: all` and depends only on `cpio` and `debootstrap`:

```bash
wget https://deb.debian.org/debian/pool/main/l/live-build/live-build_20250505+deb13u1_all.deb
apt install ./live-build_20250505+deb13u1_all.deb
```

The Debian version carries an epoch, so it sorts above the distribution's own
package and `apt upgrade` will not replace it. Use the `deb13u1` build rather
than a newer one from the same pool directory: the newer files are unstable
uploads, and only this one matches the Trixie the image is built against.

`debian-archive-keyring` will also not carry the Trixie signing keys, and
debootstrap will refuse to bootstrap the chroot without them. Import them:

```bash
wget https://ftp-master.debian.org/keys/archive-key-13.asc
wget https://ftp-master.debian.org/keys/archive-key-13-security.asc
mkdir -p /usr/share/keyrings/
gpg --no-default-keyring --keyring=/usr/share/keyrings/debian-archive-keyring.gpg --import archive-key-13.asc
gpg --no-default-keyring --keyring=/usr/share/keyrings/debian-archive-keyring.gpg --import archive-key-13-security.asc
```

## Getting started with building your images

Clone this branch on the build machine:

```bash
git clone --branch amd64 https://github.com/univrs-cloud/virgo.git
```

Add `--depth 1` for a clone without history, which is enough for a build
machine but not for development.

The clone path must not contain spaces, because debootstrap cannot handle them.

Then adjust `config` if needed and build:

```bash
sudo ./build.sh
```

Outputs are written to `deploy/`: the `.iso`, its SHA256 checksum, the installed
package manifest, and the ZFS build information. The build log is in
`work/live-build/build.log`.

`./build.sh --prepare` writes the live-build configuration without building, so
you can inspect `work/live-build/config` first. `./clean.sh` removes
everything builds leave in `work/` and `deploy/`, downloaded packages included.

## Config

`build.sh` reads its settings from the `config` file in the repository, a
bash file that sets the variables below.

 * `IMG_NAME` (Default: `virgo-$RELEASE-$ARCH`, for example: `virgo-trixie-amd64`)

   The base name of the ISO to build. The release and architecture are fixed at
   `trixie` and `amd64` by this branch.

 * `IMG_DATE` (Default: today, `YYYY-MM-DD`)

   The build date used in the output filename.

 * `IMG_FILENAME` (Default: `$IMG_DATE-$IMG_NAME`)

   The name live-build builds under, inside `WORK_DIR`.

 * `IMG_SUFFIX` (Default: `-lite`)

   Suffix appended to the deployed filenames.

 * `ARCHIVE_FILENAME` (Default: `image_$IMG_DATE-$IMG_NAME`)

   With `IMG_SUFFIX`, the name given to the ISO in `DEPLOY_DIR` and to the
   checksum, package manifest and ZFS build information written alongside it,
   for example `image_2026-09-05-virgo-trixie-amd64-lite.iso`.

 * `WORK_DIR`  (Default: `$BASE_DIR/work/live-build`)

   Where the system is built. Point it at a larger or faster drive if needed.
   Must be an absolute path on a Linux filesystem; NTFS does not work.

 * `DEPLOY_DIR`  (Default: `$BASE_DIR/deploy`)

   Output directory for the finished ISO and its checksum. Must be an absolute
   path.

 * `LOCALE_DEFAULT` (Default: 'en_US.UTF-8' )

   System locale.

 * `TARGET_HOSTNAME` (Default: 'univrs' )

   Hostname of the installed system.

 * `KEYBOARD_KEYMAP` (Default: 'us' )

   Keyboard keymap. `debconf-show keyboard-configuration` on an existing
   system shows it as `keyboard-configuration/xkb-keymap`.

 * `KEYBOARD_LAYOUT` (Default: 'English (US)' )

   Keyboard layout. `debconf-show keyboard-configuration` on an existing
   system shows it as `keyboard-configuration/variant`.

 * `TIMEZONE_DEFAULT` (Default: 'Etc/UTC' )

   Time zone. An existing system has it in `/etc/timezone`.

 * `FIRST_USER_NAME` (Default: `voyager`)

   Username for the first user. The account is created during the image build
   and ships on the installed system.

 * `FIRST_USER_PASS` (Default: `intergalactic`)

   Password for the first user. If unset, the account is locked. The `root`
   account is locked in all cases.

 * `PASSWORDLESS_SUDO` (Default: `0`)

   `1` lets the first user run sudo without a password. With `0`, sudo still
   works but asks for the password.

 * `ENABLE_SSH` (Default: `1`)

   `1` starts the SSH server so the first user can log in remotely. Change the
   default password before exposing it.

  * `PUBKEY_SSH_FIRST_USER` (Default: unset)

   Written as the first user's `~/.ssh/authorized_keys`, so it must be valid
   content for that file. It does not turn SSH on by itself.

  * `PUBKEY_ONLY_SSH` (Default: `0`)

   `1` allows only key logins over SSH. It applies whenever SSH is on, even if
   SSH is enabled later.

 * `CLEAN` (Default: `0`)

   `1` removes the previous build when a new one starts, keeping the downloaded
   packages. With `0`, the build stops if a previous one is still there.

 * `STAGE_LIST` (Default: `"stage0 stage1 stage2"`)

   The stage folders to build, in order, separated by spaces. Names are
   looked up in this folder; give a full path for a stage kept elsewhere.

A second file passed with `-c` is read after `config`, so its values win:

```
./build.sh -c myconfig
```

## How the build process works

`build.sh` generates a live-build configuration, then runs `lb bootstrap`,
`lb chroot`, `lb installer` and `lb binary`. The stage directories are copied
into that configuration and run inside the chroot by a live-build hook, so
everything below happens in one chroot rather than one per stage.

The hook goes through the stages in `STAGE_LIST`, and through each folder
inside them, in name order. In each folder it handles files whose names
start with a two digit number, from `00` to `99`. For each number, in this order:

 * **NN-debconf**: answers for package questions, loaded with
   `debconf-set-selections`. `${LOCALE_DEFAULT}`, `${KEYBOARD_KEYMAP}` and
   `${KEYBOARD_LAYOUT}` are filled in.

 * **NN-packages-nr**: packages installed without their recommended packages.

 * **NN-packages**: packages to install, several per line if needed.

 * **NN-patches**: patches listed in its `series` file, applied to `/` with
   `patch -p2`.

 * **NN-run.sh**: a bash script.

After the stages:

 * Snapshot the apt sources and install `finish-install.sh`, which Debian
   Installer runs on the target through the preseed's `late_command`

 * Strip the machine identity and logs so every installed node generates its own

`build.sh` and `scripts/run-stages.sh` have the full details.

## Stage Anatomy

### Stage Overview

The build is split into three stages, each adding to the one before.

 - **Stage 0** - apt configuration.  Adds the univrs package repository and the
   ZFS pin on top of the base system live-build has already bootstrapped, and
   installs the kernel headers, firmware and microcode.

 - **Stage 1** - truly minimal system.  This stage configures GRUB defaults,
   creates the first user, locks `root`, and tunes the journal.  Debian
   Installer writes `/etc/fstab` and installs the bootloader, so neither is
   built here.

 - **Stage 2** - the full system.  Stage 2 sets timezone and charmap
   defaults, configures NetworkManager, the firewall and mDNS, installs ZFS,
   Samba, Docker, Node.js and the virgoOS packages, and creates necessary groups
   and gives the user access to sudo and the standard console hardware
   permission groups.

   The last two substages are ordering-sensitive: `10-installer` snapshots the
   apt sources before live-build rewrites them, and `99-cleanup` must run after
   every other substage.

# Troubleshooting

## `Secure Boot`

The ZFS module is built by DKMS during the image build and is not signed by a
key the firmware trusts. Disable Secure Boot in the server firmware before
installing.
