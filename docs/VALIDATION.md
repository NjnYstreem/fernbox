# Release and deployment validation

## Tests actually performed for this candidate

- JavaScript and shell syntax checks.
- Interactive setup on a disposable directory: successful first run, generated config and marker, refusal to overwrite.
- Disposable Node.js API smoke test: database initialization, rebranded page and manifest, failed and successful login, config inaccessible over HTTP, authenticated health endpoint, folder creation, upload, byte-for-byte download, suffix range, valid ZIP, recycle/restore, rejection of permanent delete for a live file, purge of explicitly trashed file and logout.
- Source scan for the original private deployment's names/addresses and runtime data. No live cloud data or config is packaged.

Test environment: Node.js 22.16.0, Linux container. These tests do not cover the full VM installer or systemd sandbox. The container's `/usr/bin/python3` lacks Pillow, so server-side preview generation was not exercised in this release candidate. Integrated browser navigation was blocked by the environment (`ERR_BLOCKED_BY_ADMINISTRATOR`); no new UI screenshot or full browser verification is claimed. The guide installs Pillow before setup.

## Required checks before public beta / stable release

- [ ] Run the whole tutorial on a newly created Hyper-V VM (not the maintainer's private VM).
- [ ] Verify service identity, no sudo rights, root-owned application files, config permissions, loopback binding, filesystem/network restrictions and startup after reboot.
- [ ] Verify Tailscale HTTPS with two intended devices, test deny rules, confirm no Funnel, check Windows firewall and host shares.
- [ ] Test Android/iOS browser navigation, installability, pinch/swipe, desktop zoom/pan and accessibility.
- [ ] Test batches of 64+ disposable photos, resumed upload after interruption, large files, quota limits, duplicate names, file browsing under load and storage exhaustion handling.
- [ ] Test video playback and posters with optional FFmpeg, image thumbnails, capture dates, caches and unsupported format fallbacks.
- [ ] Test 2FA and single-use recovery codes, session revocation, Vault encrypt/decrypt and wrong-passphrase rejection; review cryptographic and authentication code.
- [ ] Test backup script on separately mounted storage and restore into a second clean VM; compare file hashes.
- [ ] Review crash consistency, concurrent uploads, resource limits, security of all endpoints and media decoders, and test the actual service sandbox.
- [ ] Check project name availability, copyright/license choice and third-party notices before publication; enable private vulnerability reporting and secret scanning.

## Smoke test locally

Install an updated Node.js 22 LTS with SQLite and CRC32 support and Python 3, then run:

```bash
npm run check
npm test
bash -n scripts/install.sh
bash -n scripts/backup.sh
```

The smoke test is independent of the live service; it uses a temporary directory and randomly selected loopback port. It requires enough free filesystem space for the application's 5% reserve check. Never change the production storage path for a test.
