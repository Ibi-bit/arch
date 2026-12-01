#!/usr/bin/env bash
# arch-apps: grouped, keyboard-first app installer for a fresh Arch machine.
set -euo pipefail

VERSION="1.0.0"
DRY_RUN=0
LIST_ONLY=0
ASSUME_YES=0
CATALOG_FILE=""

usage() {
    cat <<'EOF'
arch-apps - pick and install apps on Arch Linux

Usage: arch-apps.sh [options]

Options:
  --dry-run        Show what would be installed, make no changes
  --list           Print the catalog and exit
  --catalog FILE   Use a custom catalog file instead of the built-in one
  --yes            Skip the final confirmation
  -h, --help       Show this help

Install methods:
  official         pacman
  aur              paru or yay
  flatpak          Flathub, installed per-user
  npm              npm global package, installed under ~/.local
  appimage         downloads to ~/Applications

One-liner:
  sudo pacman -Syu --noconfirm curl && curl -fsSL https://ibi-bit.github.io/arch/i | bash

In the picker: x toggles, enter confirms, ctrl+a selects all.
EOF
}

die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }
info() { printf '\033[36m::\033[0m %s\n' "$*"; }
warn() { printf '\033[33mwarning:\033[0m %s\n' "$*" >&2; }

while (($#)); do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --list) LIST_ONLY=1 ;;
        --yes) ASSUME_YES=1 ;;
        --catalog)
            [[ $# -ge 2 ]] || die "--catalog needs a path"
            CATALOG_FILE=$2
            shift
            ;;
        -h|--help) usage; exit 0 ;;
        *) die "unknown option: $1 (try --help)" ;;
    esac
    shift
done

catalog_tmp=$(mktemp)
trap 'rm -f "$catalog_tmp"' EXIT

if [[ -n $CATALOG_FILE ]]; then
    [[ -r $CATALOG_FILE ]] || die "cannot read catalog: $CATALOG_FILE"
    cp "$CATALOG_FILE" "$catalog_tmp"
else
    cat >"$catalog_tmp" <<'CATALOG'
# id|category|name|description|methods
firefox|Browsers|Firefox|Private, independent web browser|official:firefox;flatpak:org.mozilla.firefox
chromium|Browsers|Chromium|Open-source Chrome base|official:chromium;flatpak:org.chromium.Chromium
brave|Browsers|Brave|Chromium with ad blocking|aur:brave-bin;flatpak:com.brave.Browser
zen|Browsers|Zen Browser|Firefox-based, vertical tabs|aur:zen-browser-bin;flatpak:app.zen_browser.zen
vesktop|Communication|Vesktop|Discord client with Vencord|aur:vesktop;flatpak:dev.vencord.Vesktop
discord|Communication|Discord|Official Discord client|official:discord;flatpak:com.discordapp.Discord
signal|Communication|Signal|Private messenger|official:signal-desktop;flatpak:org.signal.Signal
telegram|Communication|Telegram|Cloud messenger|official:telegram-desktop;flatpak:org.telegram.desktop
element|Communication|Element|Matrix chat client|official:element-desktop;flatpak:im.riot.Riot
zoom|Communication|Zoom|Video meetings|aur:zoom;flatpak:us.zoom.Zoom
thunderbird|Communication|Thunderbird|Desktop email client|official:thunderbird;flatpak:org.mozilla.Thunderbird
vscode|Development|VS Code|Microsoft editor and debugger|aur:visual-studio-code-bin;flatpak:com.visualstudio.code
vscodium|Development|VSCodium|Telemetry-free VS Code build|aur:vscodium-bin;flatpak:com.vscodium.codium
cursor|Development|Cursor|AI-first code editor|aur:cursor-bin
neovim|Development|Neovim|Terminal editor|official:neovim
docker|Development|Docker|Containers and compose|official:docker+docker-compose+docker-buildx
podman|Development|Podman|Rootless containers|official:podman+podman-compose
nodejs|Development|Node.js|JavaScript runtime and npm|official:nodejs+npm
rust|Development|Rust|Rust toolchain via rustup|official:rustup
python|Development|Python|Python and pip|official:python+python-pip
java|Development|Java|OpenJDK development kit|official:jdk-openjdk
dotnet|Development|.NET|.NET SDK|official:dotnet-sdk
opencode|Development|OpenCode|Terminal coding agent|npm:opencode-ai
vlc|Media|VLC|Video and audio player|official:vlc;flatpak:org.videolan.VLC
mpv|Media|mpv|Minimal video player|official:mpv
obs|Media|OBS Studio|Screen recording and streaming|official:obs-studio;flatpak:com.obsproject.Studio
gimp|Media|GIMP|Image editor|official:gimp;flatpak:org.gimp.GIMP
krita|Media|Krita|Digital painting|official:krita;flatpak:org.kde.krita
inkscape|Media|Inkscape|Vector graphics editor|official:inkscape;flatpak:org.inkscape.Inkscape
blender|Media|Blender|3D creation suite|official:blender;flatpak:org.blender.Blender
spotify|Media|Spotify|Music streaming|aur:spotify;flatpak:com.spotify.Client
handbrake|Media|HandBrake|Video transcoder|official:handbrake;flatpak:fr.handbrake.ghb
libreoffice|Office|LibreOffice|Full office suite|official:libreoffice-fresh;flatpak:org.libreoffice.LibreOffice
onlyoffice|Office|OnlyOffice|Microsoft-compatible office suite|aur:onlyoffice-bin;flatpak:org.onlyoffice.desktopeditors
obsidian|Office|Obsidian|Markdown notes and knowledge base|official:obsidian;flatpak:md.obsidian.Obsidian
joplin|Office|Joplin|Encrypted markdown notes|aur:joplin-desktop;flatpak:net.cozic.joplin_desktop
zotero|Office|Zotero|Reference manager|aur:zotero-bin;flatpak:org.zotero.Zotero
calibre|Office|Calibre|E-book library and editor|official:calibre;flatpak:com.calibre_ebook.calibre
btop|Utilities|btop|Resource monitor|official:btop
cli-tools|Utilities|CLI power tools|ripgrep, fd, fzf, bat, eza, zoxide, jq|official:ripgrep+fd+fzf+bat+eza+zoxide+jq
yazi|Utilities|Yazi|Terminal file manager|official:yazi
thunar|Utilities|Thunar|Lightweight file manager|official:thunar
7zip|Utilities|7-Zip|Archive manager|official:7zip
octopi|Utilities|Octopi|Qt GUI for pacman and AUR|aur:octopi
waypaper|Utilities|Waypaper|GUI wallpaper picker|aur:waypaper
gparted|Utilities|GParted|Partition editor|official:gparted
timeshift|Utilities|Timeshift|System snapshots and restore|official:timeshift
flatseal|Utilities|Flatseal|Flatpak permission manager|flatpak:com.github.tchx84.Flatseal
syncthing|Utilities|Syncthing|Peer-to-peer file sync|official:syncthing
qbittorrent|Utilities|qBittorrent|BitTorrent client|official:qbittorrent
localsend|Utilities|LocalSend|Local network file sharing|aur:localsend-bin;flatpak:org.localsend.localsend_app
steam|Gaming|Steam|Steam client|official:steam;flatpak:com.valvesoftware.Steam
lutris|Gaming|Lutris|Game manager|official:lutris;flatpak:net.lutris.Lutris
heroic|Gaming|Heroic|Epic and GOG launcher|aur:heroic-games-launcher-bin;flatpak:com.heroicgameslauncher.hgl
protonup|Gaming|ProtonUp-Qt|Proton and Wine version manager|aur:protonup-qt;flatpak:net.davidotek.pupgui2
mangohud|Gaming|MangoHud|Vulkan performance overlay|official:mangohud
gamescope|Gaming|Gamescope|Micro-compositor for games|official:gamescope
virtualbox|Virtualization|VirtualBox|Virtual machines|official:virtualbox+virtualbox-host-dkms
qemu-kvm|Virtualization|QEMU/KVM|VMs with libvirt and virt-manager|official:qemu-full+libvirt+virt-manager+edk2-ovmf+swtpm
boxes|Virtualization|GNOME Boxes|Simple virtual machines|official:gnome-boxes;flatpak:org.gnome.Boxes
distrobox|Virtualization|Distrobox|Containers for any distro|official:distrobox
tailscale|Network|Tailscale|WireGuard mesh VPN|official:tailscale
wireguard|Network|WireGuard|VPN tools|official:wireguard-tools
remmina|Network|Remmina|Remote desktop client|official:remmina
rustdesk|Network|RustDesk|Remote desktop|aur:rustdesk-bin
openssh|Network|OpenSSH|SSH server and client|official:openssh
CATALOG
fi

awk -F'|' '
    /^[[:space:]]*(#|$)/ { next }
    NF != 5 { printf "catalog line %d: expected 5 fields\n", NR; bad = 1; next }
    $1 == "" || $2 == "" || $3 == "" || $5 == "" { printf "catalog line %d: empty required field\n", NR; bad = 1; next }
    seen[$1]++ { printf "catalog line %d: duplicate id %s\n", NR, $1; bad = 1 }
    END { exit bad }
' "$catalog_tmp" || die "invalid catalog"

if ((LIST_ONLY)); then
    awk -F'|' '
        /^[[:space:]]*(#|$)/ { next }
        $2 != group { if (group != "") printf "\n"; printf "%s\n", $2; group = $2 }
        { printf "  %-18s %s\n", $3, $4 }
    ' "$catalog_tmp"
    exit 0
fi

[[ -r /dev/tty ]] || die "no terminal available"
[[ $(id -u) -ne 0 ]] || die "run as your normal user, not root"
command -v pacman >/dev/null || die "pacman not found; this is for Arch Linux"
command -v sudo >/dev/null || die "sudo not found; install sudo first"

aur_helper() {
    command -v paru 2>/dev/null || command -v yay 2>/dev/null
}

aur_install() {
    local helper
    helper=$(aur_helper) || return 1
    "$helper" -S --needed --noconfirm "$@"
}

ensure_prereqs() {
    info "Installing prerequisites"
    sudo -v
    local wayland_pkgs=(qt5-wayland qt6-wayland xdg-desktop-portal xdg-desktop-portal-gtk)
    if command -v hyprctl >/dev/null 2>&1; then
        wayland_pkgs+=(xdg-desktop-portal-hyprland)
    fi
    sudo pacman -Syu --needed --noconfirm --disable-download-timeout \
        base-devel git curl jq unzip fuse2 xdg-utils desktop-file-utils gum flatpak \
        "${wayland_pkgs[@]}" \
        || die "prerequisite installation failed"

    if ! aur_helper >/dev/null; then
        info "Building paru-bin as the AUR helper"
        local dir
        dir=$(mktemp -d)
        git clone --depth=1 https://aur.archlinux.org/paru-bin.git "$dir/paru-bin" \
            || die "could not clone paru-bin"
        (cd "$dir/paru-bin" && makepkg -si --noconfirm) || die "could not build paru-bin"
        rm -rf "$dir"
        hash -r
    fi

    if ! flatpak remotes --user --columns=name 2>/dev/null | grep -qx flathub; then
        flatpak remote-add --if-not-exists --user flathub \
            https://flathub.org/repo/flathub.flatpakrepo \
            || warn "could not add the Flathub remote"
    fi

    if ! pacman -Qq appimagelauncher >/dev/null 2>&1; then
        info "Installing the AppImage helper"
        aur_install appimagelauncher \
            || warn "AppImage helper failed; AppImages still run with fuse2"
    fi
}

if ((DRY_RUN)); then
    GUM_BIN=${GUM_BIN:-$(command -v gum || true)}
    [[ -n $GUM_BIN ]] || die "gum is needed for --dry-run; set GUM_BIN or install gum"
else
    ensure_prereqs
    GUM_BIN=$(command -v gum || true)
    [[ -n $GUM_BIN ]] || die "gum did not install"
fi

C_FG="#FCFCFA"
C_MUTED="#939293"
C_SURFACE="#403E41"
C_YELLOW="#FFD866"
C_CYAN="#78DCE8"
C_GREEN="#A9DC76"

banner() {
    "$GUM_BIN" style --border rounded --border-foreground "$C_SURFACE" \
        --foreground "$C_FG" --padding "0 2" --margin "0 0 1 0" \
        "arch apps" </dev/tty
}

choose_many() {
    local header=$1
    shift
    "$GUM_BIN" choose --no-limit --height 20 --header "$header" \
        --cursor.foreground "$C_YELLOW" \
        --header.foreground "$C_CYAN" \
        --selected.foreground "$C_GREEN" \
        --item.foreground "$C_FG" \
        --label-delimiter '|' "$@" </dev/tty
}

choose_one() {
    local header=$1
    shift
    "$GUM_BIN" choose --limit 1 --height 14 --header "$header" \
        --cursor.foreground "$C_YELLOW" \
        --header.foreground "$C_CYAN" \
        --item.foreground "$C_FG" \
        --label-delimiter '|' "$@" </dev/tty
}

app_field() {
    awk -F'|' -v id="$1" '$1 == id { print $2 "|" $3 "|" $4 "|" $5; exit }' "$catalog_tmp"
}

app_methods() {
    awk -F'|' -v id="$1" '$1 == id { print $5; exit }' "$catalog_tmp"
}

is_installed() {
    local kind=$1 target=$2 p
    case $kind in
        official|aur)
            IFS='+' read -r -a _pkgs <<<"$target"
            for p in "${_pkgs[@]}"; do
                pacman -Qq "$p" >/dev/null 2>&1 || return 1
            done
            return 0
            ;;
        flatpak)
            flatpak list --user --app --columns=application 2>/dev/null | grep -qx "$target"
            ;;
        npm)
            command -v opencode >/dev/null 2>&1
            ;;
        appimage)
            [[ -x $HOME/Applications/${target##*/} ]]
            ;;
        *) return 1 ;;
    esac
}

method_label() {
    local method=$1 kind=${1%%:*} target=${1#*:}
    case $kind in
        official) printf 'Official repo (pacman) - %s|%s' "$target" "$method" ;;
        aur) printf 'AUR (paru/yay) - %s|%s' "$target" "$method" ;;
        flatpak) printf 'Flatpak (Flathub) - %s|%s' "$target" "$method" ;;
        npm) printf 'npm - %s|%s' "$target" "$method" ;;
        appimage) printf 'AppImage - %s|%s' "$target" "$method" ;;
        *) printf '%s|%s' "$method" "$method" ;;
    esac
}

declare -A cat_desc=(
    [Browsers]="Web browsers"
    [Communication]="Chat, calls and email"
    [Development]="Editors, runtimes and containers"
    [Media]="Video, audio and graphics"
    [Office]="Documents, notes and books"
    [Utilities]="Files, archives and system tools"
    [Gaming]="Launchers, overlays and performance"
    [Virtualization]="Virtual machines and containers"
    [Network]="VPNs, remote access and transfers"
)

banner

mapfile -t categories < <(awk -F'|' '!/^[[:space:]]*(#|$)/ { if (!seen[$2]++) print $2 }' "$catalog_tmp")

cat_args=("All categories - install from every group|*")
for cat in "${categories[@]}"; do
    cat_args+=("$cat - ${cat_desc[$cat]:-Apps}|$cat")
done

mapfile -t chosen_cats < <(choose_many "Select categories (x toggles, enter confirms)" "${cat_args[@]}")
if ((${#chosen_cats[@]} == 0)); then
    info "Nothing selected"
    exit 0
fi

declare -A cat_seen=()
final_cats=()
for cat in "${chosen_cats[@]}"; do
    [[ -n $cat ]] || continue
    if [[ $cat == "*" ]]; then
        final_cats=("${categories[@]}")
        break
    fi
    [[ -n ${cat_seen[$cat]:-} ]] && continue
    cat_seen[$cat]=1
    final_cats+=("$cat")
done

declare -a picked_ids=()
for cat in "${final_cats[@]}"; do
    app_args=()
    while IFS='|' read -r id acat name desc methods; do
        [[ $acat == "$cat" ]] && app_args+=("$name - $desc|$id")
    done < <(awk -F'|' -v cat="$cat" '!/^[[:space:]]*(#|$)/ && $2 == cat' "$catalog_tmp")
    ((${#app_args[@]})) || continue
    mapfile -t picked < <(choose_many "$cat (x toggles, enter confirms)" "${app_args[@]}")
    for id in "${picked[@]}"; do
        [[ -n $id ]] && picked_ids+=("$id")
    done
done

declare -A seen_id=()
declare -a order=()
for id in "${picked_ids[@]}"; do
    [[ -n $id ]] || continue
    [[ -n ${seen_id[$id]:-} ]] && continue
    seen_id[$id]=1
    order+=("$id")
done

if ((${#order[@]} == 0)); then
    info "No apps selected"
    exit 0
fi

declare -A method_for=()
declare -a install_order=()
for id in "${order[@]}"; do
    IFS='|' read -r cat name desc methods < <(app_field "$id")
    [[ -n $name ]] || continue

    IFS=';' read -r -a methods_arr <<<"$methods"
    if ((${#methods_arr[@]} == 1)); then
        method=${methods_arr[0]}
    else
        method_args=()
        for m in "${methods_arr[@]}"; do
            method_args+=("$(method_label "$m")")
        done
        method=$(choose_one "$name - how should it be installed?" "${method_args[@]}")
        [[ -n $method ]] || continue
    fi

    kind=${method%%:*}
    target=${method#*:}
    if is_installed "$kind" "$target"; then
        info "$name is already installed"
        continue
    fi

    method_for[$id]=$method
    install_order+=("$id")
done

if ((${#install_order[@]} == 0)); then
    info "Everything selected is already installed"
    exit 0
fi

printf '\n'
info "Will install:"
for id in "${install_order[@]}"; do
    IFS='|' read -r cat name desc methods < <(app_field "$id")
    printf '  %-18s %s\n' "$name" "${method_for[$id]%%:*}"
done

if ((!ASSUME_YES)); then
    if ! "$GUM_BIN" confirm --default --affirmative "Install" --negative "Cancel" \
        "Install ${#install_order[@]} app(s)?" </dev/tty; then
        info "Cancelled"
        exit 0
    fi
fi

if ((DRY_RUN)); then
    printf '\n'
    for id in "${install_order[@]}"; do
        IFS='|' read -r cat name desc methods < <(app_field "$id")
        method=${method_for[$id]}
        kind=${method%%:*}
        target=${method#*:}
        case $kind in
            official) printf '  [dry-run] sudo pacman -S --needed --noconfirm %s\n' "${target//+/ }" ;;
            aur) printf '  [dry-run] paru -S --needed --noconfirm %s\n' "${target//+/ }" ;;
            flatpak) printf '  [dry-run] flatpak install --user -y --noninteractive flathub %s\n' "$target" ;;
            npm) printf '  [dry-run] npm install -g --prefix ~/.local --no-fund --no-audit %s\n' "$target" ;;
            appimage) printf '  [dry-run] curl -fL %s -o ~/Applications/%s\n' "$target" "${target##*/}" ;;
        esac
    done
    info "Dry run complete; nothing was changed"
    exit 0
fi

sudo -v
ok=0
fail=0
failed=()
for id in "${install_order[@]}"; do
    IFS='|' read -r cat name desc methods < <(app_field "$id")
    method=${method_for[$id]}
    kind=${method%%:*}
    target=${method#*:}

    case $kind in
        official)
            IFS='+' read -r -a pkgs <<<"$target"
            info "Installing $name (official)"
            if sudo pacman -S --needed --noconfirm "${pkgs[@]}"; then
                ok=$((ok + 1))
            else
                fail=$((fail + 1))
                failed+=("$name")
            fi
            ;;
        aur)
            IFS='+' read -r -a pkgs <<<"$target"
            if ! helper=$(aur_helper); then
                warn "No AUR helper available for $name"
                fail=$((fail + 1))
                failed+=("$name")
                continue
            fi
            info "Installing $name (AUR)"
            if "$helper" -S --needed --noconfirm "${pkgs[@]}"; then
                ok=$((ok + 1))
            else
                fail=$((fail + 1))
                failed+=("$name")
            fi
            ;;
        flatpak)
            info "Installing $name (Flatpak)"
            if flatpak install --user -y --noninteractive flathub "$target"; then
                ok=$((ok + 1))
            else
                fail=$((fail + 1))
                failed+=("$name")
            fi
            ;;
        npm)
            if ! command -v npm >/dev/null 2>&1; then
                warn "npm is not installed for $name"
                fail=$((fail + 1))
                failed+=("$name")
                continue
            fi
            info "Installing $name (npm)"
            if npm install -g --prefix "$HOME/.local" --no-fund --no-audit "$target"; then
                ok=$((ok + 1))
            else
                fail=$((fail + 1))
                failed+=("$name")
            fi
            ;;
        appimage)
            mkdir -p "$HOME/Applications"
            file="$HOME/Applications/${target##*/}"
            info "Installing $name (AppImage)"
            if curl -fL "$target" -o "$file" && chmod +x "$file"; then
                ok=$((ok + 1))
            else
                fail=$((fail + 1))
                failed+=("$name")
            fi
            ;;
        *)
            warn "Unknown install method for $name"
            fail=$((fail + 1))
            failed+=("$name")
            ;;
    esac
done

printf '\n'
info "$ok installed, $fail failed"
if ((${#failed[@]})); then
    warn "Failed: ${failed[*]}"
    if [[ " ${failed[*]} " == *" Steam "* ]]; then
        warn "Steam in the official repo needs [multilib] enabled in /etc/pacman.conf; choose Flatpak instead or enable multilib."
    fi
    exit 1
fi
