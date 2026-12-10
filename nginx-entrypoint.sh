#!/bin/sh
set -eu

api_host=$(printf '%s' "$API_HOST" | sed 's/[\\&|]/\\&/g')
sed "s|\\\${API_HOST}|$api_host|g" /etc/nginx/templates/default.conf.template > /etc/nginx/conf.d/default.conf
exec nginx -g 'daemon off;'
