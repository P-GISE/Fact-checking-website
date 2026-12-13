# syntax=docker/dockerfile:1
FROM node:24-alpine3.24 AS build
WORKDIR /app
COPY package*.json ./
COPY apps/api/package.json apps/api/package.json
COPY apps/web/package.json apps/web/package.json
RUN --mount=type=secret,id=proxy_ca NODE_EXTRA_CA_CERTS=/run/secrets/proxy_ca npm ci --no-audit --no-fund
COPY apps/web apps/web
RUN npm run build --workspace apps/web
FROM nginxinc/nginx-unprivileged:1.31.7-alpine3.24@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e
USER root
RUN --mount=type=secret,id=proxy_ca,target=/etc/apk/ca.pem apk upgrade --no-cache
ARG NGINX_CONFIG=nginx.conf
COPY docker/${NGINX_CONFIG} /etc/nginx/conf.d/default.conf
COPY --from=build /app/apps/web/dist /usr/share/nginx/html

RUN chmod -R a+rX /usr/share/nginx/html && chmod a+r /etc/nginx/conf.d/default.conf
USER nginx
