# Foya on k3s or Kubernetes

1. Edit the host names (`mail.northwind.com`, `northwind.com`) in `foya.yaml` and
   `ingress-traefik.yaml`.
2. Make the secrets (never commit real values):

   ```sh
   kubectl create namespace foya
   kubectl -n foya create secret generic foya-secrets \
     --from-literal=kek="$(openssl rand -base64 32)" \
     --from-literal=pepper="$(openssl rand -hex 32)" \
     --from-literal=jwt-seed="$(openssl rand -hex 32)" \
     --from-literal=setup-token="$(openssl rand -hex 32)"
   ```

   Back the `kek` up somewhere safe: if it's lost, nothing stored can be read.
3. `kubectl apply -f foya.yaml -f ingress-traefik.yaml`. The certificate needs
   [cert-manager](https://cert-manager.io) and a ClusterIssuer named `letsencrypt`.
4. Open `https://mail.<your domain>/setup`, paste the setup token
   (`kubectl -n foya get secret foya-secrets -o jsonpath='{.data.setup-token}' | base64 -d`),
   and create the first organization and its Owner.
5. `kubectl -n foya exec foya-0 -- /foya doctor` checks DNS, ports, certificates and blocklists.

Notes:

- **One replica.** One process does the sending and syncing; a second would only serve the web
  app. Storage is the `/data` volume (SQLite and stored mail). With Postgres (`DATABASE_URL`)
  and an S3 bucket (`FOYA_BLOB=s3`) it needs no volume, but it is still one replica.
- **Mail ports** need a LoadBalancer (k3s ServiceLB, MetalLB, a cloud load balancer) or
  hostPort, not an HTTP Ingress. `foya.yaml` uses a LoadBalancer with
  `externalTrafficPolicy: Local`, which keeps clients' real addresses.
  `mail-through-traefik.yaml` sends mail through k3s's Traefik instead.
- **Trusted proxies** are the pod network (`10.42.0.0/16` on k3s; change it for other clusters).
- **Certificates** come from cert-manager's Secret, mounted; renewals are picked up within a
  minute. With Traefik's own ACME instead, mount its `acme.json` read-only and set
  `FOYA_TLS_SOURCE=traefik:/path/acme.json`.
- **Upgrading** is a new image tag in `foya.yaml`, then `kubectl apply`.
- `secret.example.yaml` is the same Secret as a manifest, for GitOps with your own secret
  encryption (Sealed Secrets, SOPS).
