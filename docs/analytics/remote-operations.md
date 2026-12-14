# Remote analytics operations

This collecting release sets `scripts/pace_remote_store.py:RELEASE` to the endpoint
`https://collector.humanpace.win`, operator Apostolos Palogos and the support contact in that file.
Sharing remains off by default and nothing is sent unless a user opts in and uploads manually.
Do not release this until the collector passes the staging checks in its operator runbook.

## Client controls

Local recording defaults on; remote sharing defaults off. The first eligible
interactive session offers a short one-time invitation; browser settings provide
Enable sharing, Not now, and Don't ask again. Dismissal persists across sessions,
clear and formatting reset. Revisit through Sharing settings or commands. None
of these choices makes a remote request. Local recording must already be on to
enable sharing. Headless/SDK skips and HUMAN_PACE=0 suppress session invitations.

```text
/pace analytics share
/pace analytics share on
/pace analytics share preview
/pace analytics share upload
/pace analytics share off
/pace analytics share delete
```

Opt-in queues only future successfully recorded observations. No history import,
prompt/reply text, rating notes, raw/local session IDs, paths or project names.
Preview emits exactly the next pending bounded batch; it is not an export of
history. Each manual upload sends at most 100 events/256 KiB. A network worker
exists only for the explicit request and is killed at the remaining 10-second
command deadline, including stalled DNS/headers. No daemon or hook network I/O.

The queue holds at most 10 MiB/10,000 canonical payloads. Incoming events evict
the oldest by insertion order; seven-day-old data expires after the inclusive
UTC-day upload horizon. Status reports evictions/expiry. Evicted in-flight events
may already have reached the server; they are never reconstructed or renumbered.

Off purges pending data and preserves old credentials for deletion. Local
analytics off also disables sharing; re-enabling local recording does not opt in.
Clear purges pending remote data and rotates observation state while preserving
consent and dismissal. Previously received data requires share delete. Requests
in flight can arrive after off; delete revokes ingestion server-side. Delete
covers all saved consent epochs and their original destinations. Rerun it to
check pending deletion or retry failures. Credentials remain until completion.
Losing the private credential ledger prevents client-authenticated deletion;
contact the operator for support. Never request conversation content for recovery.

## Server

The collector server, deployment notes, retention/deletion runbook and operator checklist live in
a separate private repository (`apostelis/human-pace-collector`) and are not shipped with this
plugin. The plugin only needs a reviewed collecting release that sets the endpoint, operator and
contact in `scripts/pace_remote_store.py:RELEASE`; sharing stays off until then.

The one end-to-end test that exercises client and server together skips unless that repository is
on `PYTHONPATH`:

```sh
PYTHONPATH=../human-pace-collector python3 -m unittest discover -s tests -p test_remote_integration.py
```
