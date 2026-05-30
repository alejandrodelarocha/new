# Stage 1: build
FROM node:20-alpine AS builder

RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

# Workspace root manifests
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml* tsconfig.base.json* ./

# App package
COPY packages/mockup-sandbox ./packages/mockup-sandbox

RUN pnpm install --frozen-lockfile
RUN pnpm --filter @workspace/mockup-sandbox build

# Stage 2: serve
FROM caddy:2-alpine

COPY --from=builder /app/packages/mockup-sandbox/dist /srv
COPY Caddyfile /etc/caddy/Caddyfile
