# syntax=docker/dockerfile:1

# ── Stage 1: build ───────────────────────────────────────────────────────────
FROM node:22-alpine AS builder

# VITE_BASE_PATH controls the URL prefix all assets are served under.
# Default "/" is appropriate for self-hosted Docker deployments.
# For GitHub Pages use "--build-arg VITE_BASE_PATH=/adr-manager-apps/".
ARG VITE_BASE_PATH=/

WORKDIR /app
RUN corepack enable && corepack prepare pnpm@11.5.1 --activate

# Workspace manifests — layer cached until dependencies change
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml ./
COPY packages/ packages/
COPY apps/adr-manager/ apps/adr-manager/
RUN pnpm install --frozen-lockfile

RUN VITE_BASE_PATH=${VITE_BASE_PATH} pnpm --filter adr-manager build

# ── Stage 2: serve ───────────────────────────────────────────────────────────
FROM nginx:1.27-alpine
COPY --from=builder /app/apps/adr-manager/dist /usr/share/nginx/html
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY docker/config.js.template /docker/config.js.template
COPY docker/entrypoint.sh /docker/entrypoint.sh
RUN chmod +x /docker/entrypoint.sh
EXPOSE 80
ENTRYPOINT ["/docker/entrypoint.sh"]
