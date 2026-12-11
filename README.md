<div align="center">
  <img src="app/icon.svg" width="88" height="88" alt="Fernbox logo" />
  <h1>Fernbox</h1>
  <p><strong>Your own cloud, from the ground up.</strong></p>
  <p>Turn a computer you already own into a private cloud.<br/>Learn the setup, run the server, and access your files from anywhere on your private network.</p>
  <p>
    <img alt="Version 0.1.0 beta 2" src="https://img.shields.io/badge/version-0.1.0--beta.2-657b62?style=flat-square" />
    <img alt="Node.js 22.16+" src="https://img.shields.io/badge/Node.js-22.16%2B-339933?style=flat-square&logo=nodedotjs&logoColor=white" />
    <img alt="Debian 13" src="https://img.shields.io/badge/Debian-13-A81D33?style=flat-square&logo=debian&logoColor=white" />
    <img alt="SQLite" src="https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white" />
    <img alt="License MIT" src="https://img.shields.io/badge/license-MIT-657b62?style=flat-square" />
  </p>
  <p>
    <a href="#build-your-own-cloud"><strong>Get started</strong></a> &nbsp;·&nbsp;
    <a href="docs/INSTALL.md">Full tutorial</a> &nbsp;·&nbsp;
    <a href="#features">Features</a> &nbsp;·&nbsp;
    <a href="docs/MAINTENANCE.md">Maintenance</a> &nbsp;·&nbsp;
    <a href="SECURITY.md">Security</a>
  </p>
</div>

---

## A cloud that starts at home

Fernbox is a DIY personal cloud project for anyone who wants to turn an existing computer into their own private file storage server. It combines a clean, Drive-inspired interface with a practical, step-by-step guide to virtual machines, Linux, storage and secure remote access.

You don't need a rented VPS, a public domain or a new physical disk partition to follow the recommended setup. Use the included source code, choose your own storage quota and access your files from a computer or phone through your private network.

The project is designed for learning as much as everyday file management.

> [!IMPORTANT]
> **Early beta / release candidate.** Fernbox is a single-user educational project, not an independently audited or production-hardened storage service. Keep independent backups, use a private network and do not expose the server to the public internet. A complete fresh Hyper-V deployment test is still pending.

## Contents

[What Fernbox offers](#features) · [Screenshots](#application-screenshots) · [Architecture](#how-it-works) · [Requirements & installation](#build-your-own-cloud) · [Using your cloud](#using-your-cloud) · [Maintenance](#everyday-maintenance) · [Troubleshooting](#quick-troubleshooting) · [Documentation](#documentation) · [Development](#development--validation)

## Features

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>File management</h3>
      <ul>
        <li>Responsive list and grid views</li>
        <li>Multi-file selection and folder navigation</li>
        <li>Favorites, pinned folders, tags and collections</li>
        <li>Search, filters, custom menus and dialogs</li>
        <li>Recycle bin, restoration and selected Undo actions</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Gallery & media</h3>
      <ul>
        <li>Cached image thumbnails and photo previews</li>
        <li>Capture-date timeline when metadata is available</li>
        <li>Swipeable photo and video viewer</li>
        <li>Fullscreen, pinch zoom, Ctrl + scroll and mouse pan</li>
        <li>Optional FFmpeg video posters</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>Transfers & storage</h3>
      <ul>
        <li>Drag-and-drop and folder uploads</li>
        <li>Resumable uploads and transfer progress</li>
        <li>File downloads and folder ZIP exports</li>
        <li>Configurable storage quota and disk reserve</li>
        <li>File integrity and backup utilities</li>
      </ul>
    </td>
    <td valign="top">
      <h3>Private by design</h3>
      <ul>
        <li>Dedicated Linux service account</li>
        <li>Loopback-only server with private HTTPS access</li>
        <li>Password login, optional TOTP and recovery codes</li>
        <li>Optional encrypted Vault for small files</li>
        <li>Live CPU, RAM, storage and uptime dashboard</li>
      </ul>
    </td>
  </tr>
</table>

Fernbox retains its own minimal sage-green theme, with mobile bottom navigation, keyboard shortcuts and an immersive media viewer. No unrelated productivity apps, public sharing service, WebDAV or privileged browser terminal.

## Application screenshots

These are browser captures of the Fernbox v0.1.0-beta.2 frontend running against a disposable Fernbox backend with sample files. The resource readings are from the test environment, not a recommended server specification. The browser test harness forwarded API requests to the actual running server because direct browser navigation was unavailable; no simulated API values or AI-generated UI mockups were used. The mobile capture uses an emulated viewport.

### Overview

![Fernbox Overview with server health, storage quota, runtime and quick actions](screenshots/overview.png)

### My Drive

![Fernbox file manager showing folders, thumbnails and file actions](screenshots/my-drive.png)

### Gallery

![Fernbox gallery showing photo and video thumbnails](screenshots/gallery.png)

<details>
<summary><strong>More views: media viewer, tools and mobile</strong></summary>

### Media viewer

![Fernbox fullscreen photo viewer](screenshots/media-viewer.png)

### Tools

![Fernbox tools workspace](screenshots/tools.png)

### Mobile gallery

<p align="center"><img src="screenshots/mobile-gallery.png" width="340" alt="Fernbox mobile gallery and bottom navigation" /></p>

</details>

[Sample media credits and capture details](screenshots/README.md).

## How it works

<div align="center">
  <img src="docs/architecture.svg" width="840" alt="Fernbox architecture: Windows host, Debian guest, private virtual disk, and Tailscale HTTPS access from authorized devices" />
</div>

The recommended setup runs Fernbox inside a dedicated Debian virtual machine on Windows. The application listens on localhost, and Tailscale Serve provides private HTTPS access to authorized devices. Your host computer must stay awake and connected for the cloud to be available.

An existing dedicated Debian 13 machine can skip the Windows and virtual-machine setup chapters.

## Build your own cloud

**New to servers? Start with the [complete step-by-step installation guide](docs/INSTALL.md).** It explains where to run commands, what output to expect and how to verify your setup.

| Stage | What you'll do |
| :--- | :--- |
| **01 · Prepare** | Check hardware, Windows edition, virtualization and available disk space. |
| **02 · Create a VM** | Enable Hyper-V, download Debian and create a dedicated virtual disk. |
| **03 · Install Linux** | Install Debian, create a user and connect over SSH. |
| **04 · Install Fernbox** | Install prerequisites, transfer the source and choose your storage quota. |
| **05 · Test locally** | Verify authentication, upload, download and recycle-bin behavior. |
| **06 · Connect remotely** | Configure private Tailscale HTTPS, review access rules and test mobile access. |
| **07 · Maintain** | Enable startup, monitor storage, back up files and verify recovery. |

### Requirements

| Component | Recommended starting point |
| :--- | :--- |
| Windows host | Supported Windows 11 Pro/Enterprise, virtualization enabled, 8 GB RAM or more |
| Linux guest | Debian 13 amd64, 2 GB RAM, 1–2 vCPUs |
| Virtual disk | 60 GiB dynamic VHDX, with sufficient host disk headroom |
| Runtime | Updated Node.js 22 LTS, at least 22.16.0 with SQLite and CRC32 support |
| Image processing | Python 3 and Pillow |
| Optional video posters | FFmpeg |
| Private remote access | Tailscale on the server and client devices |

Storage capacity is configurable. A 25 GB cloud quota is an example, not a minimum. Hardware, electricity, internet service and third-party plan costs depend on your setup.

### Before you start

- Back up important files to a separate physical device. The cloud is not itself a backup.
- Make sure your Windows drive has enough space for the entire maximum size of the virtual disk, plus room for normal Windows use.
- Use a new virtual machine or a dedicated Debian 13 server. **Never run the fresh installer over an existing installation.**
- You do not need to create a new Windows partition, share your Windows drives, disable the firewall or open router ports.

> [!TIP]
> Already have a dedicated Debian 13 machine? Skip to [Step 4](#step-4--install-the-required-software). Commands in this guide are grouped by the system where they must be run. `VM_IP`, `cloudadmin` and example paths must be replaced with your own values where applicable.

### Step 1 · Prepare Windows and Hyper-V

**On Windows:** open Task Manager → Performance → CPU and confirm that virtualization is enabled. Use a supported Windows edition with Hyper-V (the guide targets Windows 11 Pro/Enterprise). If you use an unsupported edition or host, consult the full guide before proceeding.

Open **PowerShell as Administrator**:

```powershell
systeminfo
Get-Volume | Select-Object DriveLetter, SizeRemaining, Size
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
```

Restart Windows if prompted. Download and verify the Debian 13 amd64 netinst ISO from the [official Debian download page](https://www.debian.org/download).

### Step 2 · Create and install your Linux VM

Open **Hyper-V Manager → New → Virtual Machine**. Use the following starting configuration:

| Setting | Example value |
| :--- | :--- |
| VM name | `FernboxVM` |
| Generation | 2 |
| Startup RAM | 2048 MB |
| Virtual processors | 1–2 |
| Network | Default Switch (NAT) |
| Virtual disk | New dynamically expanding 60 GiB VHDX |
| Installation media | Debian 13 amd64 ISO |
| Secure Boot template | Microsoft UEFI Certificate Authority |
| Automatic checkpoints | Disabled for this guide |

<div align="center">
  <img src="docs/vm-checklist.svg" width="740" alt="Illustrated virtual machine configuration checklist" />
</div>

Start the VM and select Debian's installation option. Choose your language, keyboard and time zone. Set a hostname such as `fernbox-vm`. Leave the root password blank for sudo-based administration, and create your own normal Linux account (for example `cloudadmin`).

For partitioning, select **Guided — use entire disk** only after verifying that the selected disk is your newly created, empty virtual disk. Select all files in one partition. During software selection, enable **SSH server** and **standard system utilities**, and deselect desktop environments. Finish the installation and eject the ISO if needed before rebooting.

> [!WARNING]
> The Debian installer formats the selected disk. Never select an existing disk with personal files or attach your physical Windows drives to the VM. If the disk shown is not the new virtual disk you created, stop.

### Step 3 · Connect to your server

**Inside Debian**, sign in with the Linux account you created and run:

```bash
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,MODEL
free -h
df -h /
ip -4 addr show
sudo -v
sudo ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Check the virtual disk and note the IPv4 address of the Ethernet adapter. **On Windows CMD**, connect using your Linux username and VM address:

```cmd
ssh cloudadmin@VM_IP
```

Compare the first SSH host fingerprint with the one you obtained inside Debian before accepting it. Enter your Linux password. Password typing may be invisible; that is normal. You should now see a Linux shell prompt, for example `cloudadmin@fernbox-vm:~$`.

The Default Switch IP can change after rebooting. Use `ip -4 addr show` in the VM console to check it again if SSH stops connecting.

### Step 4 · Install the required software

**Inside Debian:**

```bash
sudo apt update
sudo apt upgrade
sudo apt install --no-install-recommends ca-certificates curl unzip python3 python3-pil iproute2
```

Fernbox requires an updated Node.js 22 LTS runtime (at least 22.16.0) with built-in SQLite and CRC32. The Debian default package may be too old. Follow the [full prerequisites guide](docs/INSTALL.md#7-install-prerequisites) to install a trusted Node.js build. One documented option uses NodeSource:

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesource-22-setup.sh
less /tmp/nodesource-22-setup.sh
```

Review the downloaded script, then press `q` to exit `less`. Only run it if you trust the source and understand the administrator-level changes it makes:

```bash
sudo bash /tmp/nodesource-22-setup.sh
sudo apt install nodejs
/usr/bin/node --version
/usr/bin/node --input-type=module -e "import {DatabaseSync} from 'node:sqlite'; import {crc32} from 'node:zlib'; console.log(typeof DatabaseSync, typeof crc32)"
/usr/bin/python3 -I -c 'import PIL; print(PIL.__version__)'
```

Expected output: a supported Node version, `function function`, and a Pillow version number. For optional video thumbnails, install FFmpeg:

```bash
sudo apt install --no-install-recommends ffmpeg
```

### Step 5 · Download the Fernbox source

On this GitHub repository, select **Code → Download ZIP**. Extract it on Windows and rename the extracted project folder to `fernbox`. It should contain `app/`, `scripts/`, `docs/` and `README.md`.

In **Windows CMD** (not the SSH terminal), transfer the source. Replace the path, Linux username and address with your actual values:

```cmd
scp -r "C:\Users\YOUR_NAME\Downloads\fernbox" cloudadmin@VM_IP:~/
```

Return to your **Debian SSH terminal**:

```bash
cd ~/fernbox
ls
node --check app/server.mjs
bash -n scripts/install.sh
```

If you downloaded the project directly onto your dedicated Debian server, extract it there instead and enter the resulting project directory.

### Step 6 · Install Fernbox

Inspect the installer and service definition before running them with administrator privileges:

```bash
less scripts/install.sh
less scripts/fernbox.service
```

Press `q` after reviewing each file. Then run:

```bash
sudo bash scripts/install.sh
```

Follow the on-screen prompts:

1. Enter `INSTALL` to confirm a fresh installation.
2. Choose the cloud quota in decimal GB within the displayed limit (25 GB is an example for a 60 GiB virtual disk).
3. Enter `CREATE` to create the configuration and storage.
4. Save the generated **Fernbox website password** somewhere private. This is not your Debian login password.

The installer creates a dedicated non-login Linux service account, configures the systemd service, and keeps application code separate from writable storage. No personal Windows files should be shared with the VM.

Verify installation:

```bash
systemctl is-enabled fernbox
systemctl is-active fernbox
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8766/api/status
sudo ss -ltnp 'sport = :8766'
```

| Check | Expected result |
| :--- | :--- |
| Automatic startup | `enabled` |
| Service | `active` |
| Unauthenticated API | `401` (correct: login required) |
| Listening address | `127.0.0.1:8766`, not all interfaces |

If any check fails, stop and consult [Troubleshooting](docs/MAINTENANCE.md#troubleshooting) before enabling remote access.

### Step 7 · Open your cloud locally

In a **new Windows CMD window**, open a temporary SSH tunnel:

```cmd
ssh -N -L 127.0.0.1:8767:127.0.0.1:8766 cloudadmin@VM_IP
```

Keep the window open. In your Windows browser, visit `http://127.0.0.1:8767/` and sign in with the website password from Step 6. For a dedicated Debian server, use an equivalent SSH tunnel from your client computer.

Create a test folder, upload and download a disposable photo, and try moving it to the recycle bin and restoring it. Check that the downloaded file matches the original. Close the temporary tunnel using Ctrl+C when finished.

### Step 8 · Access your cloud from anywhere

Fernbox is designed for **private HTTPS access through Tailscale**, not public internet hosting. Create your own tailnet and install Tailscale on your Windows PC and mobile device using the [official downloads](https://tailscale.com/download).

Inside Debian, follow the [official Linux installation instructions](https://tailscale.com/docs/install/linux) or the detailed [remote access chapter](docs/INSTALL.md#11-set-up-private-remote-https-using-tailscale). Once installed:

```bash
sudo tailscale up
sudo tailscale serve --bg http://127.0.0.1:8766
sudo tailscale serve status
sudo tailscale funnel status
```

Sign into your own tailnet and follow the HTTPS setup prompts. Use the exact HTTPS address returned by Serve, which should be marked **tailnet only**. The address will be unique to your setup. Keep Tailscale connected on the devices you use to access Fernbox.

Review and restrict your Tailscale access policy so only authorized devices can reach the server on TCP 443. See the [network restrictions chapter](docs/INSTALL.md#12-restrict-network-access) for a dedicated-tailnet example and warnings about shared networks.

> [!IMPORTANT]
> Do not enable Tailscale Funnel, public port forwarding or public reverse proxies. Keep your operating systems, Node.js and media packages updated. Tailscale access controls do not replace the app password, VM isolation or independent backups.

### Step 9 · Keep your cloud available

The installer enables the Fernbox service at boot. In Hyper-V Manager → FernboxVM → Settings, set **Automatic Start Action** to always start automatically and **Automatic Stop Action** to shut down the guest operating system. A 60-second startup delay is optional.

In Debian:

```bash
systemctl is-enabled fernbox tailscaled
systemctl is-active fernbox tailscaled
```

Both services should be enabled and active. Test a normal host restart only after finishing transfers and protecting important files. Your host must remain powered on, awake and connected to the network for Fernbox to be available.

---

## Using your cloud

| Section | What you can do |
| :--- | :--- |
| **My files** | Create folders, upload files, rename, move, select and download. |
| **Gallery** | Browse media, swipe between items, use fullscreen and zoom. |
| **Overview** | Monitor guest CPU, RAM, disk, quota and service uptime. |
| **Favorites / Recent** | Return to important or recently accessed files. |
| **Recycle bin** | Restore files or confirm permanent deletion. |
| **Tools & settings** | Manage appearance, collections, security and backups. |

On desktop, use Ctrl + mouse wheel to zoom the open photo and hold the left mouse button to pan it. On mobile, swipe between media and pinch to zoom. Browser support determines which video formats can play.

To use Fernbox on a phone, connect Tailscale, open your private HTTPS address in the browser and sign in. Use **Add to Home Screen / Install app** if offered by your browser. Mobile backups are manual imports, not background sync.

## Everyday maintenance

Run these commands in **Debian**, not Windows:

| Task | Command |
| :--- | :--- |
| Check cloud service | `systemctl is-active fernbox` |
| Inspect memory | `free -h` |
| Check disk space | `df -h /` |
| Check uptime | `uptime` |
| Read recent logs | `sudo journalctl -u fernbox -n 60 --no-pager` |
| Restart (after transfers finish) | `sudo systemctl restart fernbox` |
| Check private HTTPS | `sudo tailscale serve status` |

**Where data lives:** application code and configuration are under `/opt/fernbox/app`; stored files and their database are under `/var/lib/fernbox-data`. Do not copy files directly into the internal Storage directory or manually edit the database.

### Backup & recovery

Back up the complete data directory and configuration together, not just the stored blobs. The provided backup script is designed for a dedicated, separately mounted backup filesystem. Follow the [maintenance guide](docs/MAINTENANCE.md#backup-protect-both-file-data-and-metadata) to verify the mount, stop transfers and create a cold backup. Test recovery in a separate disposable VM before relying on backups. Do not attach your personal Windows drives to the guest for this purpose.

## Quick troubleshooting

| Problem | First thing to check |
| :--- | :--- |
| SSH connection fails | VM running? Use the VM console to find the current local IPv4 address. |
| Wrong password | Linux login and Fernbox website login are separate. |
| Fernbox installer refuses to run | Check prerequisites and existing installation paths; never bypass the safety checks. |
| `401` from `/api/status` | Expected when not authenticated. Sign in through the SSH tunnel. |
| Website won't open on phone | Check Tailscale connection, private Serve status and access policy. |
| Upload stops | Check quota, disk reserve, unfinished uploads and connection; keep originals. |
| Thumbnails slow or missing | Check Pillow, optional FFmpeg, format support and initial cache generation. |
| Video won't play | Check the downloaded original and your browser's codec support. |
| Server goes offline | Confirm Windows is awake, VM is running and both services are active. |

More detailed explanations: [Maintenance & troubleshooting](docs/MAINTENANCE.md).

## Documentation

| Guide | Description |
| :--- | :--- |
| [Installation](docs/INSTALL.md) | The complete Windows-to-Debian walkthrough, from hardware checks to mobile access. |
| [Maintenance](docs/MAINTENANCE.md) | Logs, troubleshooting, backups and recovery. |
| [Security policy](SECURITY.md) | Deployment boundaries, known risks and vulnerability reporting. |
| [Validation](docs/VALIDATION.md) | Completed tests, remaining checks and deployment verification. |
| [Contributing](CONTRIBUTING.md) | How to report bugs and help improve the project. |
| [Changelog](CHANGELOG.md) | Release history. |

## Built with

**Frontend:** HTML, CSS and vanilla JavaScript.  
**Backend:** Node.js and SQLite, using built-in Node modules.  
**Media:** Python / Pillow, with optional FFmpeg.  
**Deployment:** Debian, systemd, Hyper-V and Tailscale.

No npm dependencies are required for the application itself.

<details>
<summary><strong>Repository structure</strong></summary>

```text
fernbox/
├── app/              # Browser UI, server, setup and static assets
├── scripts/          # Linux installer, systemd unit and backup utility
├── docs/             # Complete tutorial, architecture and maintenance
├── screenshots/      # Application screenshots and credits
├── tests/            # Disposable API smoke test
├── package.json
├── README.md
├── SECURITY.md
├── CONTRIBUTING.md
├── CHANGELOG.md
└── LICENSE
```

</details>

## Development & validation

With the required Node.js and Python versions installed, run from the repository root:

```bash
npm run check
npm test
```

The smoke test uses a disposable local instance and does not require the installed cloud service. Fresh setup, authentication, file upload/download, ZIP export and recycle/restore were tested for this candidate. Full systemd deployment, mobile browser testing, preview generation in the release environment and backup restoration remain to be verified. See the [validation checklist](docs/VALIDATION.md) for details.

<details>
<summary><strong>Known limitations</strong></summary>

- Single owner account; collections are not separate permission boundaries.
- ZIP downloads are limited to less than 4 GB and at most 5,000 entries.
- Media previews and playback depend on formats, decoder limits and browser support. Video posters do not transcode videos.
- The optional Vault supports files up to 20 MB, requires trust in the server-delivered browser code and has no passphrase recovery. Ordinary cloud files are not encrypted at rest by Fernbox.
- The browser-local app lock is not server-side authentication.
- Mobile photo imports are manual; automatic background synchronization is not included.
- A virtual machine and a separate partition are not substitutes for independent backups. Guest quota protection cannot guarantee free space on the host.

</details>

## Contributing

Fernbox is an early-stage learning project. Improvements to the beginner guide, accessibility, performance, testing and security are especially welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request, and follow the [security policy](SECURITY.md) for sensitive issues.

## License

The included [MIT License](LICENSE) is the proposed license for the first public release, subject to maintainer confirmation.

---

<div align="center">
  <img src="app/icon.svg" width="36" alt="Fernbox" />
  <p><strong>Build it. Host it. Make it yours.</strong></p>
  <p>Fernbox · A DIY personal cloud project</p>
  <a href="docs/INSTALL.md">Start building your cloud →</a>
</div>
