# etherpad-jitsi

Etherpad for the shared document button of Jitsi Meet, as run by Freifunk München for meet.ffmuc.net.

- **Notice on new pads** (`ep_ffmuc_meetpad/welcome.html`): every new pad starts with a short bold notice that it is separate from the main Etherpad, is deleted after its lifetime and can be read by anyone who knows the room name (Jitsi uses the room name as the pad name).
- **Removal after the last edit** (`ep_ffmuc_meetpad/expire.js`): pads whose last edit is older than `delay` seconds (default 86400) are removed every `interval` seconds (default 600); pads with a connected client are kept. Nothing is archived, pad names are not logged.

Image: `ghcr.io/freifunkmuc/etherpad-jitsi:<etherpad version>-rN` (also `<etherpad version>`, `latest`, `sha-<commit>`), built and smoke-tested by `.github/workflows/docker.yml`; the Etherpad base image is pinned by digest and bumped by Dependabot.

## Settings

Mount your own `settings.json` to `/opt/etherpad-lite/settings.json`. Plugin settings:

```json
"ep_ffmuc_meetpad": {"delay": 86400, "interval": 600}
```

(`ep_ffmuc_expire` is read as well, the plugin's earlier name.) In Jitsi Meet set `etherpad_base` to `https://<pad host>/p/` and add `etherpad` to the toolbar; allow framing only from the Meet origin (`Content-Security-Policy: frame-ancestors`).

## Test

```sh
docker build -t etherpad-jitsi:test . && test/smoke.sh etherpad-jitsi:test
```

## License

Apache-2.0, like Etherpad.
