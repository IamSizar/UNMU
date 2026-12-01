# Static UNMU website served by Caddy. Only public files are copied.
FROM caddy:2-alpine
COPY Caddyfile /etc/caddy/Caddyfile
COPY index.html privacy.html terms.html support.html /srv/
COPY css /srv/css
COPY js /srv/js
COPY fonts /srv/fonts
COPY assets /srv/assets
COPY .well-known /srv/.well-known
