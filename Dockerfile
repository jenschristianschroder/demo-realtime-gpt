# SPA Dockerfile (multi-stage)
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci
COPY . .
RUN npm run build

FROM mcr.microsoft.com/azurelinux/base/nginx:1.30.6-2-azl3.0.20261120
RUN set -eu; \
    version="$(rpm -q --qf '%{VERSION}-%{RELEASE}' nginx)"; \
    nginx -v; \
    echo "NGINX package version: ${version}"; \
    test "$(rpm --eval "%{lua:print(rpm.vercmp('${version}', '1.30.6-2'))}")" -ge 0; \
    mkdir -p /etc/nginx/conf.d /etc/nginx/templates /usr/share/nginx/html; \
    grep -Fq 'include /etc/nginx/nginx.conf.default;' /etc/nginx/nginx.conf; \
    sed -i 's|include /etc/nginx/nginx.conf.default;|include /etc/nginx/conf.d/*.conf;|' /etc/nginx/nginx.conf; \
    cp /etc/nginx/mime.types.default /etc/nginx/mime.types; \
    ln -sf /dev/stdout /var/log/nginx/access.log; \
    ln -sf /dev/stderr /var/log/nginx/error.log
COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx-entrypoint.sh /usr/local/bin/nginx-entrypoint.sh
ENV API_HOST=api:3001
EXPOSE 80
CMD ["/bin/sh", "/usr/local/bin/nginx-entrypoint.sh"]
