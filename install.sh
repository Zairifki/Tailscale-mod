#!/bin/sh
set -eu

project='Tailscale-mod'
release_base="https://github.com/Zairifki/$project/releases/download"

fail() {
    printf '%s: %s\n' "$project" "$1" >&2
    exit 1
}

[ "$(id -u)" -eq 0 ] || fail 'Connect to the router over SSH as root.'
if [ ! -r /etc/openwrt_release ] && [ ! -r /etc/openwrt_version ]; then
    fail 'OpenWrt firmware could not be detected.'
fi

manager=${1:-}
[ "$#" -le 1 ] || fail 'Usage: sh install.sh [opkg|apk]'
if [ -z "$manager" ]; then
    if command -v opkg >/dev/null 2>&1; then
        manager=opkg
        if command -v apk >/dev/null 2>&1; then
            fail 'Both opkg and apk are present. Run sh install.sh opkg or sh install.sh apk with the native package manager.'
        fi
    elif command -v apk >/dev/null 2>&1; then
        manager=apk
    else
        fail 'Neither opkg nor apk is available on this firmware.'
    fi
fi

case "$manager" in
    opkg)
        tag='v1.0.0-r1'
        package='Tailscale-mod_1.0.0-r1_all.ipk'
        digest='b1b65d2e6812abc072541180208bbae64f7108bff67177810d27f90a57b14f18'
        ;;
    apk)
        tag='v1.0.0-r1'
        package='Tailscale-mod-1.0.0-r1.apk'
        digest='975cf6bbbb9d73037140bbb5b18e3d0b3b3690e0f8c0676cc37aa0bb82c3e644'
        ;;
    *)
        fail 'Usage: sh install.sh [opkg|apk]'
        ;;
esac

for command in "$manager" sha256sum mktemp; do
    command -v "$command" >/dev/null 2>&1 || fail "Required command unavailable: $command."
done

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    fail 'Neither CURL nor WGET is available.'
fi

download() {
    if command -v curl >/dev/null 2>&1; then
        if curl -fL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 15 --max-time 180 -o "$1" "$2"; then
            return 0
        fi
        echo 'CURL failed; trying WGET.' >&2
    fi
    if command -v wget >/dev/null 2>&1; then
        for attempt in 1 2 3; do
            rm -f "$1"
            if wget -T 30 -O "$1" "$2"; then return 0; fi
            sleep 2
        done
    fi
    rm -f "$1"
    echo 'Download failed. Check GitHub connectivity, DNS, proxy and TLS certificates.' >&2
    return 1
}

umask 077
work_dir=$(mktemp -d "/tmp/$project.XXXXXX") || fail 'Could not create a temporary directory.'
trap 'rm -rf "$work_dir"' EXIT
trap 'exit 1' HUP INT TERM
cd "$work_dir"

printf '%s: using %s to install %s.\n' "$project" "$manager" "$package"
download "$package" "$release_base/$tag/$package" || fail 'Download failed. Check internet access, TLS certificates, or the release URL.'
printf '%s  %s\n' "$digest" "$package" | sha256sum -c - || fail 'Checksum verification failed.'

case "$manager" in
    opkg)
        opkg update || fail 'Could not refresh the firmware package feeds.'
        opkg install "./$package" || fail 'Installation failed. Check the package-manager output for conflicts or missing dependencies.'
        ;;
    apk)
        apk update || fail 'Could not refresh the firmware package feeds.'
        # The release provides an unsigned local APK. The SHA-256 check above pins its bytes.
        apk add --allow-untrusted "./$package" || fail 'Installation failed. Check the package-manager output for conflicts or missing dependencies.'
        ;;
esac

printf '%s: installation complete.\n' "$project"
