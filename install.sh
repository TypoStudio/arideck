#!/bin/sh
# Installs ari-deck-host, the Ari Deck host for Linux servers (docs/public/linux-host-guide.md), in one line:
#
#   curl -fsSL https://arideck.app/install.sh | sh
#   curl -fsSL https://github.com/TypoStudio/arideck/raw/main/install.sh | sh
#
# Options come after `sh -s --`:
#
#   curl -fsSL https://arideck.app/install.sh | sh -s -- --method tar
#
#   --version <x.y.z>   another release than the one this script was made with
#   --method <how>      deb | rpm | tar (default: the system's package manager, else tar)
#   --help
#
# What it does: picks the release file for this machine (amd64 or arm64; .deb, .rpm, or the static
# binary), downloads it from the release on GitHub, checks its SHA-256 against the list this script
# was made with, and installs it — as the package would: the binary, a systemd unit that is not
# started, /etc/ari-deck/host.toml (kept if there is one), the system user `ari-deck`, and the
# relay key of this server, printed at the end. Run it again to update; the config and
# /var/lib/ari-deck stay as they are, and a running host is restarted.
#
# Everything sits in main(), called on the last line, so a download cut short runs nothing.

set -eu

REPO="${ARI_DECK_HOST_REPO:-TypoStudio/arideck}"
# Filled in by scripts/host-package/release-assets.sh. Unfilled (this file in the source tree),
# the script needs --version and trusts the release's own SHA256SUMS.
STAMPED_VERSION="0.3.3"
STAMPED_SUMS_SHA256="cf91419f52e629cf396363741f8104a99552c990615bc7a2fa665c92babd8185"

say() { printf '%s\n' "ari-deck-host: $*"; }
fail() { printf '%s\n' "ari-deck-host: $*" >&2; exit 1; }

usage() {
  cat <<'TEXT'
Installs ari-deck-host, the Ari Deck host for Linux servers.

  curl -fsSL https://arideck.app/install.sh | sh -s -- [options]

  --version <x.y.z>   another release than the one this script was made with
  --method <how>      deb | rpm | tar (default: the system's package manager, else tar)
  --help
TEXT
}

have() { command -v "$1" >/dev/null 2>&1; }

# Runs a command as root: directly, or through sudo (which asks on the terminal, also under a pipe).
as_root() {
  if [ "$(id -u)" = 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

download() { # url file
  if have curl; then
    curl -fsSL --proto '=https' --tlsv1.2 --retry 3 -o "$2" "$1"
  elif have wget; then
    # BusyBox wget (Alpine) has no --https-only; the SHA-256 check guards the files either way.
    if wget --help 2>&1 | grep -q -- --https-only; then
      wget -q --https-only -O "$2" "$1"
    else
      wget -q -O "$2" "$1"
    fi
  else
    fail "needs curl or wget"
  fi
}

# A test may point the script at a plain-HTTP server of its own; nothing else may.
download_any() { # url file
  case "$1" in
    https://*) download "$1" "$2" ;;
    http://*)
      [ "${ARI_DECK_HOST_TEST_BASE_URL:-}" ] || fail "refusing a plain-http address: $1"
      if have curl; then curl -fsSL -o "$2" "$1"; else wget -q -O "$2" "$1"; fi
      ;;
    *) fail "not an address: $1" ;;
  esac
}

sha256() { # file
  if have sha256sum; then
    sha256sum "$1" | awk '{print $1}'
  elif have shasum; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif have openssl; then
    openssl dgst -sha256 -r "$1" | awk '{print $1}'
  else
    fail "needs sha256sum, shasum or openssl to check the download"
  fi
}

detect_arch() {
  case "$(uname -m)" in
    x86_64 | amd64) echo amd64 ;;
    aarch64 | arm64) echo arm64 ;;
    *) fail "this machine is $(uname -m); there are builds for x86_64 (amd64) and aarch64 (arm64) only" ;;
  esac
}

detect_method() {
  if have dpkg; then
    echo deb
  elif have rpm; then
    echo rpm
  else
    echo tar
  fi
}

asset_name() { # method arch version
  case "$1" in
    deb) echo "ari-deck-host_$3_$2.deb" ;;
    rpm)
      case "$2" in amd64) echo "ari-deck-host-$3-1.x86_64.rpm" ;; arm64) echo "ari-deck-host-$3-1.aarch64.rpm" ;; esac
      ;;
    tar) echo "ari-deck-host_$3_linux_$2.tar.gz" ;;
  esac
}

install_deb() { # file
  if have apt-get; then
    as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$1"
  else
    as_root dpkg -i "$1"
  fi
}

install_rpm() { # file
  # The package needs nothing from the system's repositories: none are read (an offline server,
  # a slow mirror).
  if have dnf; then
    as_root dnf install -y --disablerepo='*' "$1"
  elif have yum; then
    as_root yum install -y --disablerepo='*' "$1"
  elif have zypper; then
    as_root zypper --non-interactive install --allow-unsigned-rpm "$1"
  else
    as_root rpm -U --replacepkgs "$1"
  fi
}

# The static binary: the same files and steps as the packages, by hand.
install_tar() { # file workdir
  have tar || fail "needs tar"
  mkdir "$2/tar"
  tar -xzf "$1" -C "$2/tar"
  dir="$2/tar/ari-deck-host"
  for f in ari-deck-host ari-deck-host.service host.toml postinstall.sh; do
    [ -f "$dir/$f" ] || fail "the archive has no $f"
  done
  as_root install -d -m 0755 /usr/bin
  as_root install -m 0755 "$dir/ari-deck-host" /usr/bin/ari-deck-host
  if [ -d /run/systemd/system ] || have systemctl; then
    as_root install -d -m 0755 /etc/systemd/system
    as_root install -m 0644 "$dir/ari-deck-host.service" /etc/systemd/system/ari-deck-host.service
  fi
  as_root install -d -m 0755 /etc/ari-deck
  if as_root test -e /etc/ari-deck/host.toml; then
    say "keeping /etc/ari-deck/host.toml"
  else
    as_root install -m 0640 "$dir/host.toml" /etc/ari-deck/host.toml
  fi
  as_root sh "$dir/postinstall.sh"
}

main() {
  version="$STAMPED_VERSION"
  pinned="$STAMPED_SUMS_SHA256"
  method=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --version) [ $# -ge 2 ] || fail "--version needs a version"; version="${2#v}"; pinned=""; shift 2 ;;
      --version=*) version="${1#--version=}"; version="${version#v}"; pinned=""; shift ;;
      --method) [ $# -ge 2 ] || fail "--method needs deb, rpm or tar"; method="$2"; shift 2 ;;
      --method=*) method="${1#--method=}"; shift ;;
      -h | --help) usage; exit 0 ;;
      *) fail "unknown option: $1 (--help)" ;;
    esac
  done
  case "$version" in
    @*@ | "") fail "this copy of the script is not from a release: give --version <x.y.z>" ;;
  esac
  case "$version" in
    *[!0-9A-Za-z.+~-]*) fail "not a version: $version" ;;
  esac
  case "$pinned" in @*@) pinned="" ;; esac

  [ "$(uname -s)" = Linux ] || fail "this is for Linux servers (this is $(uname -s)); on a Mac, use the Ari Deck app"
  if [ "$(id -u)" != 0 ] && ! have sudo; then
    fail "run it as root, or install sudo"
  fi

  arch="$(detect_arch)"
  [ "$method" ] || method="$(detect_method)"
  case "$method" in
    deb) have dpkg || fail "--method deb needs dpkg" ;;
    rpm) have rpm || fail "--method rpm needs rpm" ;;
    tar) ;;
    *) fail "--method is deb, rpm or tar, not $method" ;;
  esac
  asset="$(asset_name "$method" "$arch" "$version")"

  base="${ARI_DECK_HOST_TEST_BASE_URL:-https://github.com/$REPO/releases/download/host-v$version}"
  work="$(mktemp -d "${TMPDIR:-/tmp}/ari-deck-host.XXXXXX")"
  # The package manager may run as another user (apt's _apt): the folder must be readable.
  chmod 0755 "$work"
  trap 'rm -rf "$work"' EXIT INT TERM

  say "version $version, $arch, $method"
  download_any "$base/SHA256SUMS" "$work/SHA256SUMS" || fail "could not download the file list of version $version ($base/SHA256SUMS)"
  if [ "$pinned" ]; then
    [ "$(sha256 "$work/SHA256SUMS")" = "$pinned" ] || fail "the release's file list is not the one this script was made with — stopped, nothing installed"
  else
    say "no checksum pinned in this script for $version: checking against the release's own list"
  fi
  want="$(awk -v f="$asset" '{n=$2; sub(/^\*/, "", n); sub(/^\.\//, "", n)} n == f {print $1}' "$work/SHA256SUMS")"
  [ "$want" ] || fail "version $version has no $asset"

  say "downloading $asset"
  download_any "$base/$asset" "$work/$asset" || fail "could not download $base/$asset"
  [ "$(sha256 "$work/$asset")" = "$want" ] || fail "$asset does not match its SHA-256 — stopped, nothing installed"
  chmod 0644 "$work/$asset"

  was_active=""
  if have systemctl && [ -d /run/systemd/system ] && systemctl is-active --quiet ari-deck-host 2>/dev/null; then
    was_active=1
  fi

  case "$method" in
    deb) install_deb "$work/$asset" ;;
    rpm) install_rpm "$work/$asset" ;;
    tar) install_tar "$work/$asset" "$work" ;;
  esac

  if [ "$was_active" ]; then
    # The packages stop nothing on update; the new binary takes over here.
    as_root systemctl daemon-reload || true
    as_root systemctl restart ari-deck-host && say "restarted the running host"
  fi

  say "installed $(/usr/bin/ari-deck-host --version 2>/dev/null || echo "$version")"
  if ! [ -d /run/systemd/system ]; then
    say "no systemd here: run it yourself as the ari-deck user — ari-deck-host run /etc/ari-deck/host.toml"
  fi
  say "guide: https://github.com/$REPO#linux-host"
}

main "$@"
