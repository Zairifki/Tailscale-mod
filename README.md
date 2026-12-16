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

From your computer, connect with `ssh root@192.168.1.1`. Substitute your router’s IP address if needed. On the router, run `command -v opkg` or `command -v apk` to check the package manager. Install **one** matching package. OpenWrt 24.10 uses `opkg` and OpenWrt 25.12 uses `apk`. For custom firmware, use the package manager and feeds supplied with that build.

**Requirements** LuCI, RPCD, `jsonfilter`, `jshn`, and a `tailscale` package compatible with the router architecture and firmware. The firmware must also provide the `tailscaled` daemon. Compatibility depends on the firmware, LuCI version, and available dependencies. Installation on a router has yet to be tested.

### IPK

```sh
cd /tmp &&
wget -O 'Tailscale-mod_1.0.0-r1_all.ipk' 'https://github.com/Zairifki/Tailscale-mod/releases/download/v1.0.0-r1/Tailscale-mod_1.0.0-r1_all.ipk' &&
printf '%s  %s\n' 'b1b65d2e6812abc072541180208bbae64f7108bff67177810d27f90a57b14f18' 'Tailscale-mod_1.0.0-r1_all.ipk' | sha256sum -c - &&
opkg update &&
opkg install "./Tailscale-mod_1.0.0-r1_all.ipk"
```

### APK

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
