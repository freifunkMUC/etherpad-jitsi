# Etherpad for the shared document of Jitsi Meet, with the plugin ep_ffmuc_meetpad (notice on new pads,
# removal after the last edit), installed at build time.
FROM etherpad/etherpad:3.5.0@sha256:ab32a8f31cf49391625c3c16889db3da0c4f05080d5e956a5ce2fa43482699ef
USER root
COPY ep_ffmuc_meetpad /opt/etherpad-lite/local_plugins/ep_ffmuc_meetpad
RUN cd /opt/etherpad-lite && pnpm run plugins i --path /opt/etherpad-lite/local_plugins/ep_ffmuc_meetpad \
 && chown -R etherpad:root /opt/etherpad-lite/local_plugins /opt/etherpad-lite/src/node_modules/ep_ffmuc_meetpad
# The server runs with node alone: drop the build tool and its CVEs from the image
RUN rm -rf /usr/local/lib/node_modules/pnpm /usr/local/bin/pnpm
USER etherpad
