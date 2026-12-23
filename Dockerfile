# Etherpad for the shared document of Jitsi Meet, with the plugin ep_ffmuc_meetpad (notice on new pads,
# removal after the last edit), installed at build time.
FROM etherpad/etherpad:3.3.30@sha256:9fbdd05ea7996fe9ac7cb2e4df7ba571f546e71d8524ef8bd87f5e2918e26ce5
USER root
COPY ep_ffmuc_meetpad /opt/etherpad-lite/local_plugins/ep_ffmuc_meetpad
RUN cd /opt/etherpad-lite && pnpm run plugins i --path /opt/etherpad-lite/local_plugins/ep_ffmuc_meetpad \
 && chown -R etherpad:root /opt/etherpad-lite/local_plugins /opt/etherpad-lite/src/node_modules/ep_ffmuc_meetpad
USER etherpad
