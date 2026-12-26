# Etherpad for the shared document of Jitsi Meet, with the plugin ep_ffmuc_meetpad (notice on new pads,
# removal after the last edit), installed at build time.
FROM etherpad/etherpad:3.4.0@sha256:0651f5a6b283430062cb211023693afa339fbb84ba7309032c0df1d7f0dae125
USER root
COPY ep_ffmuc_meetpad /opt/etherpad-lite/local_plugins/ep_ffmuc_meetpad
RUN cd /opt/etherpad-lite && pnpm run plugins i --path /opt/etherpad-lite/local_plugins/ep_ffmuc_meetpad \
 && chown -R etherpad:root /opt/etherpad-lite/local_plugins /opt/etherpad-lite/src/node_modules/ep_ffmuc_meetpad
USER etherpad
