# Gmail backup (headless, Docker)

Backs up a Gmail account to NFS-hosted mbox files using
[imap-backup](https://github.com/joeyates/imap-backup) (`ghcr.io/joeyates/imap-backup:latest`).
No config file, no GUI, no secrets in this repo.

- Backs up `[Gmail]/All Mail` only, which holds every message. Backing up
  each label folder too would store the same message several times.
- Keep-all mode (the default): mail deleted in Gmail stays in the local
  backup. Later runs only fetch what's new.
- Mail lands on `10.0.0.3:/mnt/photobackup/gmail-backup` as standard mbox files.
  Read them
  offline in Thunderbird (import the mbox files) or MailStore Home.
- Docker mounts the NFS directory directly at `/data` using a named volume.
  If NFS cannot be mounted, the container cannot start; there is no local
  storage fallback.

## Setup (on the home server)

1. In Gmail: enable IMAP (Settings -> See all settings -> Forwarding and
   POP/IMAP -> Enable IMAP). Turn on 2-step verification if it isn't already,
   then create an app password at <https://myaccount.google.com/apppasswords>
   (choose Mail).
2. Clone/pull this repo on the server, then:
   ```sh
   cd homeserver/gmail-backup
   cp .env.example .env
   ```
3. Fill in `.env` with your Gmail address and the app password. `.env` is
   git-ignored and is the only place the password lives.
4. Ensure `10.0.0.3:/mnt/photobackup/gmail-backup` exists, is writable by the
   configured UID/GID, and is exported to this host. Make the runner
   executable and do a first backup:
   ```sh
   chmod +x run-backup.sh
   ./run-backup.sh
   ```
   The first run takes a while (hours for a large mailbox) — that's normal.

## Schedule

The daily run is already in `../crons/cron_backup.txt` (2am). Apply the
crontab from the repo with `../crons/restorecron.sh`, or add the line by hand:
```cron
0 2 * * * /home/saurabh/utilscripts/homeserver/gmail-backup/run-backup.sh >> $HOME/gmail-backup.log 2>&1
```

## Verify before trusting it

Check that `/mnt/photobackup/gmail-backup/` on the NFS server is roughly the
size of your Gmail storage usage, then
open one of the mbox files in Thunderbird and spot-check messages and
attachments. Only delete mail in Gmail after the backup checks out.

## Secrets

Nothing secret is committed here. The app password lives only in `.env`
(git-ignored, on the server) and is passed into the container as an
environment variable, read by imap-backup via
`--password-environment-variable`. `.env.example` holds placeholders only.

## If Gmail rejects the app password

Google steers Gmail IMAP toward OAuth2. If the app password stops working,
the fallback is [email-oauth2-proxy](https://github.com/simonrob/email-oauth2-proxy)
in front of imap-backup — that needs a Google Cloud OAuth client and is a
bigger setup; the backup itself doesn't change.
