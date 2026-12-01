# syntax=docker/dockerfile:1
# Builds the React app and serves it with nginx, which also proxies /api and /up to the
# Rails container. Used by compose.yaml at the repo root.

FROM docker.io/oven/bun:1.3.14 AS build
WORKDIR /app
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile
COPY . .
RUN bun run build

FROM docker.io/library/nginx:1.29-alpine
# The nginx image renders templates/*.template into conf.d/ with envsubst at start
COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY nginx-proxy.inc /etc/nginx/conf.d/proxy.inc
COPY --from=build /app/dist /usr/share/nginx/html
