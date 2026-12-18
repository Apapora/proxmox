# Studi

Studi (github.com/Apapora/studi), a spaced-repetition flashcard app, at
<https://studi.chad-johnston.com>, home network only. One pod serves the app and its sync API;
its SQLite database and media files live on the `studi-data` volume.

## First deploy

1. Create the namespace and the secrets (`secrets.yaml.example` says how):

   ```sh
   kubectl apply -f kubernetes/apps/studi/namespace.yaml
   cp kubernetes/apps/studi/secrets.yaml.example kubernetes/apps/studi/secrets.yaml
   $EDITOR kubernetes/apps/studi/secrets.yaml      # the password hash, and the dev address for the move
   kubectl apply -f kubernetes/apps/studi/secrets.yaml
   kubectl create secret docker-registry ghcr-pull -n studi \
     --docker-server=ghcr.io --docker-username=<GitHub user> --docker-password=<read:packages token>
   ```

2. Push to `main`. ArgoCD picks up `kubernetes/argocd/apps/studi.yaml` and deploys.
3. Check: `kubectl -n studi get pods` shows it ready, and `https://studi.chad-johnston.com/healthz`
   answers `{"status":"ok",…}` from home.

## The one-time data move

The phone's study history lives under the development address (the Tailscale one). To move it:

1. In the app at the development address: Settings › Sync › sign this device out (its data stays),
   then sign in under "Use another server" with `https://studi.chad-johnston.com`, as
   "iPhone (old)". Everything goes up. (Skip this if the phone holds nothing worth keeping, and
   import the deck at the new address instead.)
2. In Safari, open `https://studi.chad-johnston.com`, add it to the home screen, sign in as
   "iPhone". Everything comes down.
3. Check it, delete the old home screen icon, and sign out "iPhone (old)" in Settings › Sync.
4. Delete the `allowed-origins` key from `secrets.yaml`, re-apply it, and restart Studi
   (`kubectl rollout restart deployment/studi -n studi`); it was only for step 1.

## Updating Studi

Studi's CI publishes `ghcr.io/apapora/studi:<short commit id>` for every commit to its `main`.
Put the new id in `deployment.yaml`'s `image:` and push.
