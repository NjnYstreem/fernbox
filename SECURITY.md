# Security policy

Fernbox is a beta single-user educational cloud. It is not independently audited, not intended for public internet hosting, and not suitable as the sole copy of critical data.

## Deployment boundaries

- Use a supported, updated host and a dedicated Debian guest. Do not attach physical host disks, share host folders or pass through host devices.
- The server listens on IPv4 loopback only. Access it through a local SSH tunnel or private Tailscale Serve HTTPS. Never enable Funnel or public port forwarding.
- The provided systemd service runs as a non-login user, with no sudo rights, root-owned code/config, restricted network and filesystem writes. It does not prevent all possible guest or host attacks. Host firewall and VM network isolation remain separate concerns.
- Use a unique generated cloud password, enable optional TOTP, save recovery codes offline, and review/revoke sessions as needed. The same owner account is used for the whole application. Browser-local screen lock and Spaces are not access-control boundaries.
- Do not publish the generated config, database, file blobs, preview cache, upload fragments, recovery secrets or backups. Ordinary cloud files are not encrypted at rest by this application. Vault encryption is optional and relies on trusted browser code served by the application; it is limited to 20 MB files and has no passphrase recovery.
- Media parsers process untrusted uploads. Keep Python/Pillow and FFmpeg patched; do not treat this implementation as a comprehensive sandbox. Do not upload untrusted content to a sensitive deployment.
- A quota and disk reserve reduce accidental exhaustion of the guest filesystem, but do not cap all metadata/cache usage or prevent the host VHDX from consuming space. Monitor host space and keep independent backups.

## Reporting a vulnerability

Do not open a public issue containing exploit payloads, real credentials, private data or a live server address. Repository maintainers should enable GitHub private vulnerability reporting under repository settings before publishing. Use that channel to report the affected version, sanitized reproduction steps, impact and possible mitigation. No response SLA is promised. Public release is pending a maintainer security review.

## Known review gaps

Full security review, dependency/media-decoder review, crash consistency, concurrency under load, physical mobile browser testing, Tailscale ACL verification and a clean systemd deployment test are still required. The included smoke test is not a security audit. See [deployment validation](docs/VALIDATION.md).
