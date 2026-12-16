# Tailscale-mod

A LuCI add-on that provides a Tailscale Up action and a sign-in link for OpenWrt.

![Tailscale Up and sign-in flow preview in LuCI](preview.png)

*Illustration based on the package menus and features. The installed interface varies by LuCI version and theme.*

- **Tailscale Up** in **General Settings** when the existing Tailscale page is compatible.
- A **Services → Tailscale Up** menu when the add-on cannot integrate with the existing page.
- A sign-in link, connection status, and a message if the router needs approval.

## Downloads

| Format | Package version | File |
| --- | --- | --- |
| APK | `1.0.0-r1` | [Tailscale-mod-1.0.0-r1.apk](https://github.com/Zairifki/Tailscale-mod/releases/download/v1.0.0-r1/Tailscale-mod-1.0.0-r1.apk) |
| IPK | `1.0.0-r1` | [Tailscale-mod_1.0.0-r1_all.ipk](https://github.com/Zairifki/Tailscale-mod/releases/download/v1.0.0-r1/Tailscale-mod_1.0.0-r1_all.ipk) |

[All releases](https://github.com/Zairifki/Tailscale-mod/releases) · [Changelog](CHANGELOG.md)

## Install over SSH

From your computer, connect with `ssh root@192.168.1.1`. Substitute your router’s IP address if needed. Then paste this command into the router’s SSH session.

```sh
( installer=$(mktemp /tmp/Tailscale-mod-install.XXXXXX) && trap 'rm -f "$installer"' EXIT && wget -O "$installer" https://raw.githubusercontent.com/Zairifki/Tailscale-mod/main/install.sh && sh "$installer" )
```

The [installer](install.sh) detects the package manager supplied by your firmware, uses **IPK with `opkg`** or **APK with `apk`**, verifies the release SHA-256 checksum, refreshes the configured package feeds, and installs the package. If both managers are present, download `install.sh` and run it with the firmware’s native manager as the argument, for example `sh install.sh opkg`.

**Requirements** LuCI, RPCD, `jsonfilter`, `jshn`, and a `tailscale` package compatible with the router architecture and firmware. The firmware must also provide the `tailscaled` daemon. Compatibility depends on the firmware, LuCI version, and available dependencies. Installation on a router has yet to be tested.

### Manual installation with opkg

```sh
cd /tmp &&
wget -O 'Tailscale-mod_1.0.0-r1_all.ipk' 'https://github.com/Zairifki/Tailscale-mod/releases/download/v1.0.0-r1/Tailscale-mod_1.0.0-r1_all.ipk' &&
printf '%s  %s\n' 'b1b65d2e6812abc072541180208bbae64f7108bff67177810d27f90a57b14f18' 'Tailscale-mod_1.0.0-r1_all.ipk' | sha256sum -c - &&
opkg update &&
opkg install "./Tailscale-mod_1.0.0-r1_all.ipk"
```

### Manual installation with apk

```sh
cd /tmp &&
wget -O 'Tailscale-mod-1.0.0-r1.apk' 'https://github.com/Zairifki/Tailscale-mod/releases/download/v1.0.0-r1/Tailscale-mod-1.0.0-r1.apk' &&
printf '%s  %s\n' '975cf6bbbb9d73037140bbb5b18e3d0b3b3690e0f8c0676cc37aa0bb82c3e644' 'Tailscale-mod-1.0.0-r1.apk' | sha256sum -c - &&
apk update &&
apk add --allow-untrusted "./Tailscale-mod-1.0.0-r1.apk"
```

The APK command allows installation of the local package after checking its checksum. Use trusted packages only. If the router cannot download from GitHub, copy the package from your computer using `scp -O PACKAGE_FILE root@192.168.1.1:/tmp/`. Then run `cd /tmp`, skip the `wget` line, and run the same checksum and installation commands.

Open **Tailscale Up** in LuCI. Follow the sign-in link if one appears. Check the connection over SSH with `tailscale status`.

[OpenWrt package manager reference](https://openwrt.org/docs/guide-user/additional-software/opkg-to-apk-cheatsheet)
