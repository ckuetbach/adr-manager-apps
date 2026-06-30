#!/bin/sh
set -e

envsubst '${GITLAB_BASE_URL} ${GITLAB_CLIENT_ID}' \
    < /docker/config.js.template \
    > /usr/share/nginx/html/config.js

exec nginx -g 'daemon off;'
