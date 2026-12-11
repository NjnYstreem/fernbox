# Maintenance, backups and troubleshooting

## Routine maintenance

In Debian:

```bash
systemctl is-active fernbox tailscaled
free -h
df -h /
uptime
sudo journalctl -u fernbox -n 60 --no-pager
```

Check Windows' free space as well. The dynamically expanding VHDX occupies host capacity as it grows. Do not delete or compact a running VHDX; consult Hyper-V documentation for offline maintenance. Update the host, guest, Node.js and media packages regularly. Finish uploads before any restart. Reboot the guest with `sudo reboot` only when safe.

```bash
sudo systemctl restart fernbox
systemctl is-active fernbox
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8766/api/status
```

Expected `active` and `401`. No privileged website console is provided. Use SSH for service management.

## Backup: protect both file data and metadata

The database links user-facing names and folders to blob IDs. A copy of the Storage folder alone is incomplete. Save the entire data directory and the config together with the source release archive. A VM snapshot or another partition on the same physical disk is not a backup. Keep at least one offline independent copy.

The supplied backup tool takes a **cold** snapshot of data + configuration. Finish all uploads and downloads first. Set up a dedicated backup filesystem mounted at a path such as `/mnt/fernbox-backup`, on a separate physical disk. A dedicated backup VHDX on an external physical disk is one option; never pass through or share Windows personal drives with the VM. Ask a qualified administrator if you are unsure how to mount a backup disk. Verify with `findmnt` and `lsblk` before proceeding. The tool checks different filesystems but cannot prove they are on different physical disks. Do not use a path that merely points to the same host disk. Backups include credentials and personal files: use encrypted storage and restrict access.

```bash
findmnt /mnt/fernbox-backup
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,MODEL
cd ~/fernbox
sudo bash scripts/backup.sh /mnt/fernbox-backup
systemctl is-active fernbox
```

Type `BACKUP` only after checking all transfers are complete. The script temporarily stops the service, archives data + config, checks that the archive is readable, writes a SHA-256 checksum and attempts to restart the service. An interruption may leave a partial archive; do not treat it as a completed backup. If restart fails, check the journal. Disconnect offline backup storage after unmounting safely. No automatic deletion or rotation of old backups is provided.

## Recovery drill (separate clean VM only)

1. Build a new VM with adequate disk space using the same release. Do not expose it through Tailscale yet. Keep your live VM untouched. Follow the fresh installation guide to create the service user and app files.
2. Copy the trusted backup archive and its matching `.sha256` file into a private staging directory on the recovery VM. Check with `sha256sum -c ARCHIVE.tar.gz.sha256` in that directory (substitute actual name). A checksum only detects accidental changes, not malicious tampering; restore only backups you created and trust.
3. Inspect `tar -tzf ARCHIVE.tar.gz`. Expected roots are `opt/fernbox/app/config.json` and `var/lib/fernbox-data/`. Do not extract archives from unknown sources. Ensure enough disk space for staging plus restored data.
4. Stop **the test VM's** Fernbox, then extract into a new root-only staging directory. Substitute the actual absolute archive path. Never extract into `/` directly.

```bash
sudo systemctl stop fernbox
sudo install -d -m 0700 /var/tmp/fernbox-restore
sudo tar --no-same-owner -xzf /ABSOLUTE/PATH/ARCHIVE.tar.gz -C /var/tmp/fernbox-restore
sudo ls -la /var/tmp/fernbox-restore/var/lib/fernbox-data
```

5. Verify the staged `config.json` is from Fernbox and references `/var/lib/fernbox-data`. Do not display its password hash or secret marker publicly. Check the staged directory contains the marker, Database, Storage and Temp, and contains no unexpected links (the `find` output should be empty):

```bash
sudo find /var/tmp/fernbox-restore -type l -print
```

6. Only on this disposable **test VM**, preserve its empty fresh installation instead of overwriting it. Stop if either `.fresh` destination already exists. Move the staged backup into position and set ownership for the new service account.

```bash
sudo test ! -e /var/lib/fernbox-data.fresh && sudo test ! -e /opt/fernbox/app/config.json.fresh && echo 'Ready'
```

If `Ready` does not appear, stop. Otherwise:

```bash
sudo mv /var/lib/fernbox-data /var/lib/fernbox-data.fresh
sudo mv /opt/fernbox/app/config.json /opt/fernbox/app/config.json.fresh
sudo mv /var/tmp/fernbox-restore/var/lib/fernbox-data /var/lib/fernbox-data
sudo install -o root -g fernbox -m 0640 /var/tmp/fernbox-restore/opt/fernbox/app/config.json /opt/fernbox/app/config.json
sudo chown -R fernbox:fernbox /var/lib/fernbox-data
sudo chmod 0700 /var/lib/fernbox-data
sudo systemctl start fernbox
systemctl is-active fernbox
```

7. Access through a local SSH tunnel, using the **original backup's** cloud password and 2FA credentials. Verify several known files by downloading and comparing hashes, including photos, videos, folder contents and recycle-bin data. Revoke copied sessions through Settings before any remote access. Confirm the backup can actually restore data before relying on it. If the drill fails, keep the live system untouched and seek assistance. Recovery instructions have not been executed on a fresh Hyper-V VM in this release candidate.

## Updates

This is the first standalone Fernbox beta, not a replacement upgrade for an existing differently named cloud. The installer refuses an existing installation; do not rerun it as an update. Future releases should include compatible migration and rollback instructions. Until those exist, test new releases in a separate VM and preserve the original source, data and config. Backups are not an application update mechanism.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| SSH refuses connection | VM running? IP changed? `ip -4 addr show`, `systemctl is-active ssh`. |
| Incorrect Linux password | Use your own Debian username/password, not the website password. Never reinstall just to reset a password. |
| Installer refuses existing paths | Stop. Investigate what is already installed; do not delete directories or bypass the guard. |
| Startup fails | `sudo journalctl -u fernbox -n 60 --no-pager`; check Node version and Pillow, config ownership, free space. |
| Local API responds 401 | Correct for an unauthenticated request. Sign in via the SSH tunnel. |
| Website reachable locally but not on phone | Check `tailscale status`, `sudo tailscale serve status`, phone connection and grants. Never enable Funnel to fix this. |
| Upload rejected | Check quota, protected reserve, pending/unfinished uploads and duplicate names. |
| Batch upload stalls | Keep browser foregrounded, use Transfer retry/resume, check network and service logs; avoid deleting original files. |
| Thumbnails slow | First-time previews are generated on demand by a bounded worker; check Pillow/FFmpeg and free space. Unsupported formats use fallback icons. |
| Video doesn't play | Test download, browser codec support and network. A generated video poster doesn't imply playback compatibility. |
| PC sleeps or turns off | Cloud cannot be accessed until VM is awake and both services start. |
| Lost cloud password / 2FA | Do not delete data or alter the database blindly. A verified offline recovery procedure is required; preserve backups and seek help. |

## Support

Share redacted terminal output, the release version, and a minimal reproduction with disposable files. Never share config.json, recovery codes, Tailscale auth URLs or personal file names.
