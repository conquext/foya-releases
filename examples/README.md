# Ways to run Foya

Every setup runs the same signed release. Pick the one that matches how you run servers.

| You have | Use |
|---|---|
| A Linux server and nothing else | The binary and `sudo foya install` ([README](../README.md#install)). It asks a few questions, sets up DNS, certificates and a systemd service. |
| Docker | [`docker/compose.yaml`](docker/compose.yaml): Foya alone, serving HTTPS with a free Let's Encrypt certificate. |
| Docker and a reverse proxy | [`docker/compose.traefik.yaml`](docker/compose.traefik.yaml): Traefik in front, mail passed through with clients' real addresses. |
| Docker and Postgres | [`docker/compose.postgres.yaml`](docker/compose.postgres.yaml) |
| Just your laptop, to try it | [`docker/compose.local.yaml`](docker/compose.local.yaml): http://localhost:8080, no domain needed. |
| k3s or Kubernetes | [`k8s/`](k8s/) |
| Your own registry | [`docker/Dockerfile`](docker/Dockerfile): builds an image from a signed release, checking the signature first. |
| systemd, set up by hand | [`systemd/`](systemd/) |

The image is `ghcr.io/conquext/foya:<version>`, for x86_64 and arm64. Each release has its own
tag and there is no `latest`, so an upgrade is always a version you chose. It runs `foya serve`;
`--entrypoint /foya-mail` runs the standalone mail server instead.

## What every setup needs

- **A host name for the server**, e.g. `mail.northwind.com`, pointing at it. For the mail ports,
  DNS only: no CDN proxy in front.
- **Ports**: 80 and 443 for the web app, 25 to receive mail, 587 and 465 for mail apps to send,
  993 for IMAP. Many cloud providers block outgoing port 25 until you ask; `foya doctor` checks it.
- **Three secrets**: `kek` (encrypts everything stored: back it up apart from your backups; if
  it's lost, nothing stored can be read), `pepper` and `jwt_seed`. Each example shows the
  `openssl` lines that make them.
- **One copy only.** A second copy of Foya on the same data would only serve the web app.

After the first start, open the `/setup` link Foya prints in its log, create your organization
and Owner, then run `foya doctor` (`docker compose exec foya /foya doctor`): it checks DNS, ports,
certificates, reverse DNS and blocklists, and prints a fix for each problem. `foya dns records`
prints the DNS records each domain needs.

## Upgrading and backups

- **Upgrade**: change the version in `image:`, then `docker compose up -d` (or `kubectl apply`).
  Migrations run on start.
- **Back up**: `foya backup --to DIR` writes the database (SQLite; with Postgres, put your
  `pg_dump` in DIR first), every stored message and a manifest. `foya restore DIR` puts it back
  into an empty server. A backup is useless without the `kek`: keep it in a password manager,
  not beside the backups.

Free up to 5 mailboxes with no key. More mailboxes: [licence.foya.ng](https://licence.foya.ng/buy).
