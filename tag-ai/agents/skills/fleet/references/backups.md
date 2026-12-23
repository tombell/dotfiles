# Fleet backups

## Install

Each machine gets its scripts from `~/.dotfiles/host-<host>/local/bin`. Brighid runs `rpi-backup` and the Pi provides `rpi-backup-export`. `config/restic/excludes` in `tag-macos` is the shared exclude list. rcm links them into `~/.local/bin` and `~/.config`.

After `./setup macos <host>`, run `./setup backups brighid` or `./setup backups pyra` from `~/.laptop`. It writes missing credential files under `~/.config/*-backup` from 1Password, generates and loads the LaunchAgents, and checks that every repository opens. `~/.laptop/README.md` lists the 1Password items it reads. `./setup debian rpi` installs the root-owned Teleporter export and its timer on the Pi.

Setup needs 1Password only for missing files. With the 1Password app's CLI integration on, approval prompts appear on that Mac's screen, which is awkward on headless Brighid. Over an interactive SSH session, leave the integration off (or set `OP_BIOMETRIC_UNLOCK_ENABLED=false`) and run `op signin | source` to enter the account password in the terminal. A fresh machine needs `op account add` once. Agents cannot sign in this way without a TTY, so ask the user to sign in. `~/.laptop/README.md` has the details.

## Daily jobs

The Brighid and Pi backup jobs run in Brighid's logged-in macOS session. After a reboot, log in on Brighid and mount and unlock the Samsung T5 for jobs that use it. Their schedules use Europe/London.

### Brighid at 02:00 and 03:00

Brighid backs up directly to B2 at **02:00** and directly to the T5 at **03:00**. B2 needs internet access. The T5 job needs the drive mounted and unlocked. Each job captures both sources independently:

- **`hem-web`** uses SQLite's online backup API inside the running container. Restic saves the copy as `/hem.sqlite` with tag `hem-web`.
- **`~/Code`** is saved with tag `code`, including Git history and working files. Backups pass `--exclude-caches` (skipping `CACHEDIR.TAG` directories like Cargo `target/` and SwiftPM `.build/`), and the shared exclude file at `~/.config/restic/excludes` lists `node_modules`, `.blood`, `.build`, `.cache`, `.derivedData`, `.tools`, `DerivedData`, `.next`, `.venv`, and `dist`. Tracked `vendor` content is included.

### Pi at 06:00

- On the Pi, `rpi-pihole-export.timer` generates a Pi-hole Teleporter archive at **05:30** and stores it at `/var/lib/rpi-backup/teleporter.zip`.
- Brighid pulls the bundle over SSH using the Pi's `~/.local/bin/rpi-backup-export`. It requires a Teleporter export and a Homebridge instance backup less than 36 hours old. The restic snapshot, tagged `services`, contains `/rpi-services.tar` with `pihole/teleporter.zip`, `homebridge/backup.tar.gz`, `fr24feed/fr24feed.ini`, and `fr24feed/fr24feed.service`.

### Pyra at 18:00 and 19:00 local time

Pyra runs two independent jobs from its logged-in macOS session. At **18:00** it backs up directly to B2 and can run away from home with internet access. At **19:00** it backs up to Brighid's T5 over SFTP. The T5 job tries Brighid’s Tailscale MagicDNS name first and falls back to `brighid.local` if discovery or the SSH probe fails. It requires a trusted host key for the selected name, unattended SSH authentication, and the T5 to be mounted and unlocked.

- The snapshot, tagged `pyra`, contains `~/Code`, `~/.dotfiles`, `~/.laptop`, and the selected app configuration listed in `~/.local/bin/pyra-backup`.
- It uses the same `~/.config/restic/excludes` as Brighid. The job skips cloud-only files. Desktop, Rekordbox, Photos, iCloud Documents, and Downloads are outside its scope.

## Storage, retention, and alerts

| Job | LaunchAgent | T5 repository | B2 prefix | Alert deadline |
| --- | --- | --- | --- | --- |
| Brighid B2 | `local.brighid-backup-b2` | — | `restic/brighid/` | 03:00 |
| Brighid T5 | `local.brighid-backup` | `/Volumes/T5/Restic/Brighid` | — | 04:00 |
| Pi | `local.rpi-backup` | `/Volumes/T5/Restic/rpi` | `restic/rpi/` | 07:00 |
| Pyra B2 | `local.pyra-backup` | — | `restic/pyra/` | — |
| Pyra T5 | `local.pyra-backup-t5` | `/Volumes/T5/Restic/Pyra` | — | — |

The three encrypted restic repositories share the private B2 bucket `tombell-restic-backups` at `s3.eu-central-003.backblazeb2.com`. Each Brighid and Pyra job applies retention to its own repository after a successful backup. The Pi job applies retention to both repositories after the B2 copy succeeds. T5 repositories and the Pi backup keep every snapshot within 14 days of their newest snapshot, plus their 8 most recent weekly and 12 most recent monthly restore points. Brighid and Pyra B2 repositories keep their 7 most recent daily restore points (`--keep-daily 7`) to stay comfortably within the B2 free tier.

All three B2 prefixes delete hidden object versions after 1 day. Keep **Days Till Hide** blank so live restic objects do not expire based on upload age. Each Brighid and Pi job reports to its own check on the self-hosted Pigeon instance at `pigeon.builds.observer`: Brighid B2 at 02:00 (`~/.config/brighid-backup/b2/healthchecks-url`), Brighid T5 at 03:00 (`~/.config/brighid-backup/healthchecks-url`), and Pi at 06:00 (`~/.config/rpi-backup/healthchecks-url`). Each job pings `/start` when it begins so Pigeon records its duration, then pings the URL on success or `/fail` on failure. A failed start ping does not stop the backup. The Pi check covers both its T5 backup and B2 copy. The checks receive only the status, never job output. Pyra reports through its local launchd status and logs.

## Inspect or run

Run these on Brighid directly or through `fleet-exec.sh brighid`.

```fish
for job in brighid-backup brighid-backup-b2 rpi-backup
    launchctl print "gui/$(id -u)/local.$job"
    tail -n 60 ~/Library/Logs/$job/stdout.log ~/Library/Logs/$job/stderr.log
end
~/.local/bin/brighid-backup snapshots
~/.local/bin/brighid-backup --b2 snapshots
~/.local/bin/rpi-backup snapshots
~/.local/bin/rpi-backup --b2 snapshots
```

Run these on Pyra.

```fish
for job in pyra-backup pyra-backup-t5
    launchctl print "gui/$(id -u)/local.$job"
    tail -n 60 ~/Library/Logs/$job/stdout.log ~/Library/Logs/$job/stderr.log
end
~/.local/bin/pyra-backup snapshots
~/.local/bin/pyra-backup --b2 snapshots
```

To test an idle job, run `launchctl kickstart` with its service target from above. Verify the last exit code, new snapshots, and retention log. For Brighid, verify fresh snapshots in each destination and confirm in each job log that Pigeon accepted its start and result. For the Pi, also verify the B2 copy. If the Pi job reports a stale Teleporter export, check `systemctl status rpi-pihole-export.timer` and `journalctl -u rpi-pihole-export.service` on the Pi.

## Recover on another machine

Connect the T5 to a Mac and unlock it with **Samsung T5** in 1Password. Use the repository password for the machine and destination you want to restore.

| Machine | T5 path | T5 1Password item | B2 prefix | B2 1Password item |
| --- | --- | --- | --- | --- |
| Brighid | `/Volumes/T5/Restic/Brighid` | **Brighid T5 restic repository** (formerly **T5 restic repository**) | `restic/brighid/` | **Brighid B2 restic repository** |
| Pi | `/Volumes/T5/Restic/rpi` | **Pi T5 restic repository** | `restic/rpi/` | **Pi B2 restic repository** |
| Pyra | `/Volumes/T5/Restic/Pyra` | **Pyra T5 restic repository** | `restic/pyra/` | **Pyra B2 restic repository** |

For B2, use the saved application key ID and application key that grant read access to the chosen prefix as `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`. The repository URL is `s3:https://s3.eu-central-003.backblazeb2.com/tombell-restic-backups/restic/<host>`, with `brighid`, `rpi`, or `pyra` as the host. Keep credential values out of command history and logs.

The Pi's automated job reads its passwords on Brighid from `~/.config/rpi-backup/repository-password` (T5) and `~/.config/rpi-backup/b2/repository-password` (B2). Pyra reads its T5 password from `~/.config/pyra-backup/t5/repository-password`.

Use `restic -r <repository> snapshots` to choose a restore point. Run `restic -r <repository> restore <snapshot-id> --target <empty-directory> --verify` with real values in place of the placeholders. Restore to a separate directory before replacing live files. For the restored health database, verify that `sqlite3 -readonly 'file:/absolute/path/hem.sqlite?immutable=1' 'PRAGMA integrity_check;'` returns `ok`.

For the Pi, unpack the restored `rpi-services.tar` in a private directory. Import the Teleporter ZIP into Pi-hole and the Homebridge archive through Homebridge Backup & Restore. Use the Flightradar24 files to rebuild the feeder. The restored bundle may contain service credentials.

On 2026-11-27, restores from B2 verified Brighid's `hem-web` database and a Code sample, the Pi bundle, and a Pyra Code sample. Both Brighid jobs also ran successfully through launchd, and restoring `hem-web` from their T5 snapshot `b9325666` and B2 snapshot `a11e2691` passed SQLite integrity checks. A restore from Pyra’s T5 snapshot `175d4ddc` also verified a dotfiles README byte for byte. Importing the Pi archives into replacement services remains untested.
