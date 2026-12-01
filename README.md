# arch-apps

One command on a fresh Arch install, then a keyboard-driven picker for the apps you actually want.

```sh
sudo pacman -Syu --noconfirm curl && curl -fsSL https://ibi-bit.github.io/arch/i | bash
```

The picker uses `gum`: `x` toggles, `enter` confirms, `ctrl+a` selects all. Mouse is not needed.

## What the bootstrap installs

- `base-devel`, `git`, `curl`, `jq`, `unzip`
- `paru-bin` as the AUR helper, unless `paru` or `yay` already exists
- `flatpak` with the per-user Flathub remote
- `fuse2` and `AppImageLauncher` for AppImages
- `gum` for the TUI

## What the picker does

Apps are grouped by type. Each one has a short description and one or more install methods:

- `official` uses `pacman`
- `aur` uses `paru` or `yay`
- `flatpak` installs per-user from Flathub
- `npm` installs globally under `~/.local`
- `appimage` downloads into `~/Applications`

Apps that are already installed for the chosen method are skipped. A failure is reported at the end and the rest continue.

## Flags

```sh
./arch-apps.sh --list
./arch-apps.sh --dry-run
./arch-apps.sh --catalog apps.tsv
./arch-apps.sh --yes
```

## Editing the catalog

The catalog is embedded in `arch-apps.sh`. The format is:

```text
id|category|name|description|methods
firefox|Browsers|Firefox|Private web browser|official:firefox;flatpak:org.mozilla.firefox
```

Methods are separated by `;`. Multiple packages for one method use `+`:

```text
docker|Development|Docker|Containers and compose|official:docker+docker-compose+docker-buildx
```

Keep `|` out of names and descriptions, and keep descriptions short.

## Wayland

The bootstrap installs `xdg-desktop-portal`, the GTK portal, the Hyprland portal when Hyprland is present, and Qt 5/6 Wayland. The dotfiles supply the session flags (`QT_QPA_PLATFORM`, `GDK_BACKEND`, `MOZ_ENABLE_WAYLAND`, `ELECTRON_OZONE_PLATFORM_HINT`); Chrome and VS Code flags live in `chrome-flags.conf` and `code-flags.conf`. Flatpak and AppImage apps use the portal stack.

## Notes

- Steam in the official repositories needs the `multilib` repository enabled. Pick the Flatpak method instead, or enable `multilib` in `/etc/pacman.conf`.
- Flatpak apps are installed for the current user and appear in the desktop menu.
- AppImages are downloaded to `~/Applications` and made executable. AppImageLauncher handles desktop integration when it is running.
- This installs apps only. Run the dotfiles installers separately for the Hyprland configuration:

```sh
~/dotfiles/install.sh
sudo ~/dotfiles/system/install-system.sh
```
