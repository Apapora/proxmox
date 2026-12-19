# Studi

Studi (github.com/Apapora/studi), a spaced-repetition flashcard app, at
<https://studi.chad-johnston.com>. One pod serves the app and its sync API;
its SQLite database and media files live on the `studi-data` volume.

## First deploy

1. Create the namespace and the secrets (`secrets.yaml.example` says how):

   ```sh
   kubectl apply -f kubernetes/apps/studi/namespace.yaml
   cp kubernetes/apps/studi/secrets.yaml.example kubernetes/apps/studi/secrets.yaml
   $EDITOR kubernetes/apps/studi/secrets.yaml      # the password hash
   kubectl apply -f kubernetes/apps/studi/secrets.yaml
   kubectl create secret docker-registry ghcr-pull -n studi \
     --docker-server=ghcr.io --docker-username=<GitHub user> --docker-password=<read:packages token>
   ```

2. Push to `main`. ArgoCD picks up `kubernetes/argocd/apps/studi.yaml` and deploys.
3. Check: `kubectl -n studi get pods` shows it ready, and `https://studi.chad-johnston.com/healthz`
   answers `{"status":"ok",…}`.

## Reaching it

Through the Cloudflare tunnel (`cloudflared` in `kubernetes/apps/site`), at home and away. The
tunnel's routes are kept in the Cloudflare dashboard, not here:

- **Published application route:** `studi.chad-johnston.com` to
  `http://studi-svc.studi.svc.cluster.local:3000`. No Cloudflare Access: when its login expires,
  syncing in the app fails.
- **Security rule**, once the devices are signed in: block requests to this host whose path starts
  with `/api/session`. Signed-in devices keep syncing, and no new one can sign in. Turn it off for
  a minute to add a device.

Devices that use Pi-hole still go straight to Traefik through `httproute.yaml`, where the
Cloudflare rule doesn't apply.

## Updating Studi

Studi's CI publishes `ghcr.io/apapora/studi:<short commit id>` for every commit to its `main`.
Put the new id in `deployment.yaml`'s `image:` and push.
