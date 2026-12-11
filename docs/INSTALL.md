# Build your own cloud: Windows to Fernbox, step by step

This guide assumes an Intel/AMD 64-bit Windows PC and no previous Linux experience. It uses a separate Debian 13 VM rather than installing a server directly on Windows. If you already have a dedicated Debian 13 machine, start at Step 7. Do not run this fresh installer over an existing cloud.

## 1. Understand what you are building

Windows hosts a virtual computer. Debian runs inside that computer. Fernbox stores files in the virtual disk and serves an authenticated website on local port 8766. Tailscale Serve provides HTTPS access within your private tailnet. The Windows host must be awake, connected and running the VM. This is not an online VPS or a third-party backup.

![Architecture](architecture.svg)

**Safety first:** back up valuable host files to independent storage. You do not need to shrink or format a Windows partition, share your C: or D: drives, change their permissions, or attach physical disks to the VM. A dynamic virtual disk can grow and fill the host disk: check space regularly. Do not treat one disk, a partition, or VM checkpoints as an independent backup.

## 2. Check Windows and hardware

Use a supported Windows 11 Pro or Enterprise installation for this guide. Windows 10 reached ordinary end of support on October 14, 2025; use a supported host or applicable extended updates. Home edition does not provide the supported Hyper-V role used here. Check [Microsoft requirements](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements) first.

Open Task Manager → Performance → CPU. Confirm virtualization is enabled. If not, consult your PC manufacturer's instructions for enabling Intel VT-x or AMD-V in firmware; don't change unrelated settings. Open **PowerShell as Administrator** (not Debian):

```powershell
systeminfo
Get-ComputerInfo -Property WindowsProductName,HyperVRequirement*
Get-Volume | Select-Object DriveLetter,SizeRemaining,Size
```

If Hyper-V is already running, `systeminfo` may say a hypervisor was detected rather than list its requirements. Choose a drive with ample available capacity. Example: a 60 GiB virtual disk and 25 GB cloud quota, leaving space for Debian, temporary uploads, protected reserve and host applications. Allow additional host headroom beyond the full virtual disk maximum. Do not choose these numbers blindly if your disk is small.

## 3. Enable Hyper-V and download Debian

In Administrator PowerShell:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
```

Restart Windows if prompted. Search the Start menu for **Hyper-V Manager**. If it is missing, verify Windows edition and firmware virtualization before continuing. See the [official Hyper-V installation instructions](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/install-hyper-v).

Download the latest Debian 13 amd64 netinst ISO from [Debian](https://www.debian.org/download). Use the published SHA512 checksum and signature information on the download page to verify it. In PowerShell, `Get-FileHash -Algorithm SHA512 "C:\path\to\downloaded.iso"` computes the hash; compare it to the trusted Debian checksum for that exact ISO. Do not use a random mirror file without verification.

## 4. Create a virtual machine

In Hyper-V Manager:

1. Select your computer → **New → Virtual Machine**.
2. Name it `FernboxVM`. If choosing another location, use a **new folder** on a drive with adequate capacity, for example `D:\VMs\FernboxVM`. This is a folder, not a partition.
3. Select **Generation 2**.
4. Assign 2048 MB startup memory. Leave dynamic memory off for a predictable allocation. On a low-memory host, reduce this only after assessing requirements.
5. Connect to **Default Switch** (NAT). Do not use an external bridged switch for this guide.
6. Create a new dynamically expanding VHDX with a maximum of 60 GiB, not a physical/pass-through disk or an existing VHDX.
7. Select the downloaded Debian ISO as the installation media; finish the wizard.
8. Before starting, open VM Settings → Security. Enable Secure Boot with **Microsoft UEFI Certificate Authority**. Settings → Processor: allocate 1 or 2 virtual processors. Settings → Checkpoints: disable automatic checkpoints for this guide, to avoid unnoticed disk growth.
9. Ensure there are no host folders, physical disks or extra data drives attached. Start the VM and click Connect.

![Virtual machine settings checklist (diagram, not a screenshot)](vm-checklist.svg)

## 5. Install Debian inside the VM

In the Hyper-V console, select Debian's **Install** or **Graphical install** option. Choose language, country, keyboard layout and time zone. Allow DHCP networking. Choose a hostname such as `fernbox-vm`, leave domain blank unless needed. Leave the root password blank so the ordinary administrative account can use sudo; create a normal user such as `cloudadmin` with a strong Linux password. This is distinct from the website password generated later.

For partitioning, choose **Guided — use entire disk** only after confirming the displayed disk is the newly created **virtual** disk, usually listed as a Microsoft Virtual Disk. Never perform this step on the Windows host, an existing VM containing files, or a physical disk. If anything looks unexpected, cancel. Use all files in one partition; confirm changes to that virtual disk only. Select a Debian package mirror if asked. At software selection, deselect desktop environments, select **SSH server** and **standard system utilities**. Finish the install and remove/eject the ISO in Hyper-V before rebooting if necessary.

Log into Debian as your own Linux user. Password typing may appear blank; this is normal. In the **Debian terminal**, run:

```bash
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,MODEL
free -h
df -h /
ip -4 addr show
hostname -I
```

Only the virtual disk should be visible. Check that the displayed capacity and available disk space match your intended allocation. If an unexpected physical disk is visible, stop and review VM settings. Run `sudo -v` to verify your administrator password. If sudo is unavailable, fix the Debian administrator setup before proceeding using the official [Debian installation guide](https://www.debian.org/releases/stable/amd64/).

## 6. Connect to Debian over SSH

The Hyper-V Default Switch assigns a local IP dynamically. In Debian, identify the IPv4 address on the Ethernet adapter (`ip -4 addr show`). In Windows CMD, substitute that IP and your own username; example placeholders are not literal values:

```cmd
ssh cloudadmin@VM_IP
```

The first time, compare the host fingerprint to the output of this command run **inside the Hyper-V console** before accepting it:

```bash
sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

If Windows does not have OpenSSH Client, install it using Windows Optional Features. If SSH fails, check `systemctl is-active ssh` inside Debian and confirm the IP. The prompt should become `cloudadmin@fernbox-vm:~$`. Do not expose SSH through router port forwarding. Prefer SSH keys when you are familiar with them.

## 7. Install prerequisites

These commands are for Debian 13. In the Debian SSH terminal:

```bash
sudo apt update
sudo apt upgrade
sudo apt install --no-install-recommends ca-certificates curl unzip python3 python3-pil iproute2
```

Install Node.js 22 LTS from a trusted source. Debian 13's default `nodejs` package may be Node 20, which does not meet this application's requirements. One supported path uses the third-party NodeSource APT repository. Read the script before running it with root privileges; if you prefer another trusted installation method, it must provide a current supported Node with `/usr/bin/node` available.

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesource-22-setup.sh
less /tmp/nodesource-22-setup.sh
# Press q to exit less after review.
sudo bash /tmp/nodesource-22-setup.sh
sudo apt install nodejs
/usr/bin/node --version
/usr/bin/node --input-type=module -e "import {DatabaseSync} from 'node:sqlite'; import {crc32} from 'node:zlib'; console.log(typeof DatabaseSync, typeof crc32)"
/usr/bin/python3 -I -c 'import PIL; print(PIL.__version__)'
```

Expected: Node version 22.16.0 or newer within a supported release line; `function function`; a Pillow version number. Node's SQLite experimental warning may appear in Node 22. See [Node.js downloads](https://nodejs.org/en/download/) and [NodeSource instructions](https://github.com/nodesource/distributions). For optional video posters:

```bash
sudo apt install --no-install-recommends ffmpeg
ffmpeg -version
```

## 8. Transfer the source

From the project repository, use **Code → Download ZIP** or a release archive. Extract it on Windows into a new directory named `fernbox`, for example `C:\Users\YOUR_NAME\Downloads\fernbox`. The folder should contain `app`, `scripts`, `docs` and `README.md`. In **Windows CMD** (not SSH), replace the example path, username and IP:

```cmd
scp -r "C:\Users\YOUR_NAME\Downloads\fernbox" cloudadmin@VM_IP:~/
```

Back in the Debian SSH terminal:

```bash
cd ~/fernbox
ls
node --check app/server.mjs
bash -n scripts/install.sh
```

Read the source/installer before granting sudo. If the extracted directory is called `fernbox-main`, use that name instead.

## 9. Install Fernbox and set your storage quota

This is a fresh install. The installer creates a non-login service account `fernbox`, root-owned application files at `/opt/fernbox/app`, and a new private data directory `/var/lib/fernbox-data`. It refuses existing paths or service accounts. It does not change host permissions or install Tailscale.

```bash
sudo bash scripts/install.sh
```

Type `INSTALL` at the confirmation. Enter your desired quota in **decimal GB** within the maximum displayed. For a 60 GiB guest disk, 25 GB is a conservative example, not a requirement. Type `CREATE`. The setup generates a unique website password; store it in a password manager. Never paste it into GitHub or share a terminal screenshot containing it. Linux SSH credentials are separate.

Expected last line: `Fernbox is running locally; unauthenticated API correctly returns 401.` If startup fails, do not configure remote access or rerun the installer blindly. See [troubleshooting](MAINTENANCE.md).

```bash
systemctl is-enabled fernbox
systemctl is-active fernbox
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8766/api/status
sudo ss -ltnp 'sport = :8766'
```

Expected: `enabled`, `active`, `401`, and `127.0.0.1:8766` (not `0.0.0.0`). Root owns code and config; only the dedicated service user writes the data directory. The systemd unit restricts network access to localhost and filesystem writes to that data directory (plus private temporary space). These protections reduce risk but are not a complete sandbox or security audit.

## 10. Test locally before remote access

In a separate Windows CMD window, set up a temporary encrypted SSH tunnel. Replace the IP and username:

```cmd
ssh -N -L 127.0.0.1:8767:127.0.0.1:8766 cloudadmin@VM_IP
```

Keep this CMD open; enter `http://127.0.0.1:8767/` into your local Windows browser. Sign in with the generated **website** password. Try creating a folder, uploading a disposable image, downloading it and restoring it from the recycle bin. Do not store your only copy. Ctrl+C in the tunnel window closes this temporary connection.

## 11. Set up private remote HTTPS using Tailscale

Create your own Tailscale account/tailnet and enable strong account authentication. Install the Windows and mobile apps from [official downloads](https://tailscale.com/download). Follow the [Linux instructions](https://tailscale.com/docs/install/linux) on Debian. An installer can be downloaded and inspected before execution:

```bash
curl -fsSL https://tailscale.com/install.sh -o /tmp/tailscale-install.sh
less /tmp/tailscale-install.sh
sudo sh /tmp/tailscale-install.sh
sudo tailscale up
```

Open the authorization link and sign into your own tailnet. Do not share authorization URLs. Install/sign into Tailscale on your PC and phone using the appropriate account. Check `tailscale status` and `tailscale ip -4` on Debian. Enable MagicDNS and HTTPS certificates in your tailnet as prompted by Serve. HTTPS certificate issuance can put the machine/tailnet DNS name in public certificate-transparency logs; choose neutral names without personal information.

```bash
sudo tailscale serve --bg http://127.0.0.1:8766
sudo tailscale serve status
sudo tailscale funnel status
```

Follow any HTTPS authorization prompt. Use the exact `https://<machine>.<tailnet>.ts.net` address returned by Serve in your browser. It should say **tailnet only**. Do not enable Funnel, router port forwarding or public reverse proxies. See [Serve documentation](https://tailscale.com/docs/reference/tailscale-cli/serve) and [HTTPS documentation](https://tailscale.com/docs/how-to/set-up-https-certificates).

## 12. Restrict network access

A default tailnet policy may allow more access than you intend. In the Tailscale admin console, review existing grants and ACLs. For a **new tailnet only used by this project**, you can use a grants policy like the following, substituting your own Tailscale IPv4 addresses from the admin console (the examples below are placeholders within the CGNAT address range):

```json
{
  "grants": [
    {
      "src": ["100.64.1.10", "100.64.1.11"],
      "dst": ["100.64.1.20"],
      "ip": ["tcp:443"]
    }
  ]
}
```

Here source devices are your PC and phone, destination is your Debian VM. Save the old policy first. This is a complete example only for a dedicated test tailnet: do not replace a shared/work tailnet policy, remove administrative access accidentally or leave a wildcard allow-all rule in place alongside the restricted grant. Review and validate with the admin console before saving. Policies affect Tailscale traffic, **not** all Hyper-V/LAN traffic. No Tailscale SSH or subnet routes are needed. Disable incoming Tailscale connections on Windows if appropriate; never turn off your host firewall or share Windows folders just to make this work. Verify allowed devices can access HTTPS and unintended devices cannot.

## 13. Phone access and everyday use

Connect your phone to Tailscale. Open the private HTTPS URL in a current browser and sign in. Test both Wi-Fi and mobile data. Use the browser's Add to Home Screen / Install App option if offered. This is a PWA, not a native Android or iOS background-sync app. Keep the browser open during bulk uploads. Photos/videos can be imported manually. Set up optional TOTP 2FA in Settings, store its recovery codes offline, and verify a separate login before logging out of all existing sessions.

## 14. Start automatically with Windows

The install enables the Linux service. Confirm both Linux services:

```bash
systemctl is-enabled fernbox tailscaled
systemctl is-active fernbox tailscaled
```

In Hyper-V Manager → VM Settings → Automatic Start Action, select **Always start this virtual machine automatically**, optionally with a 60-second delay. Automatic Stop Action → **Shut down the guest operating system**. Verify using Administrator PowerShell:

```powershell
Get-VM -Name "FernboxVM" | Select-Object Name,State,AutomaticStartAction,AutomaticStartDelay,AutomaticStopAction
```

When convenient, finish transfers, make sure you have a backup, and test a normal Windows restart. The website should become available after the VM and Tailscale start. The host must remain powered on and awake; do not disable sleep unless appropriate for your hardware and energy use. For outages, read [maintenance and backups](MAINTENANCE.md).

## 15. Before trusting it with important files

Complete the [deployment checklist](VALIDATION.md), make an independent backup and test recovery in a separate VM. Keep Debian, Windows, Node, Tailscale, Pillow and FFmpeg updated. This guide does not establish zero risk or guarantee file durability. The source is a beta and is not independently audited.
