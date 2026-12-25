# Foya releases

Signed builds of [Foya](https://foya.ng), business email for you, your team and AI agents. This
repository holds downloads only; the source lives elsewhere.

Each release has `foya` and `foya-mail` for Linux (x86_64 and aarch64, static, the web app
inside), `SHA256SUMS`, and `SHA256SUMS.minisig`.

## Install

1. Download the binary for your machine and both `SHA256SUMS` files from the
   [latest release](https://github.com/conquext/foya-releases/releases/latest).
2. Check the signature, then the sums:

   ```sh
   minisign -Vm SHA256SUMS -P RWRHcFs9KKyCcInk3ayD/XF8nxcNOnv5H9N19DxwgYdb9SsHtuxwZrjo
   sha256sum -c SHA256SUMS --ignore-missing
   ```

3. Install and set up:

   ```sh
   chmod +x foya-<version>-x86_64-linux-musl
   sudo install -m 0755 foya-<version>-x86_64-linux-musl /usr/local/bin/foya
   sudo foya install --domain northwind.com --dns cloudflare
   foya doctor
   ```

## Docker, Kubernetes and other setups

```sh
docker pull ghcr.io/conquext/foya:<version>
```

[`examples/`](examples/) has a ready setup for each way of running it: Docker Compose (alone,
behind Traefik, or with Postgres), a laptop trial on localhost, k3s and Kubernetes, a Dockerfile
for your own registry, and systemd by hand.

Free up to 5 mailboxes with no key. More mailboxes: [licence.foya.ng](https://licence.foya.ng/buy).
