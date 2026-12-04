# shadow-trigger (Hetzner server)

GitHub's scheduler starts fewer and fewer of the shadow workflow's slots, while a
manual dispatch starts at once. This timer on the server dispatches `shadow.yml`
at 00:23, 06:23, 12:23 and 18:23 UTC. GitHub still runs the pass; the workflow's
own schedule stays as a backup, and its concurrency group queues any overlap.
It stops dispatching after 2026-12-31 02:30 UTC, when the record ends.

## Token
A fine-grained personal access token: resource owner yodablocks, only the
`leanvault` repository, permission Actions: Read and write (Metadata: Read is
added automatically), expiry about 2027-01-31. Stored root-only in
`/etc/shadow-trigger/github_token`; systemd hands it to each run (LoadCredential).

## Install (as root on the server)
    install -d -m 0755 /opt/shadow-trigger
    install -m 0755 trigger.sh /opt/shadow-trigger/trigger.sh
    install -m 0644 shadow-trigger.service shadow-trigger.timer /etc/systemd/system/
    install -d -m 0700 /etc/shadow-trigger
    # token: umask 077; cat > /etc/shadow-trigger/github_token   (paste, Enter, Ctrl-D)
    systemctl daemon-reload
    systemctl start shadow-trigger.service && journalctl -u shadow-trigger -n 5 --no-pager
    systemctl enable --now shadow-trigger.timer

## Check / stop
    systemctl list-timers shadow-trigger.timer
    journalctl -u shadow-trigger --since -2d --no-pager
    systemctl disable --now shadow-trigger.timer
