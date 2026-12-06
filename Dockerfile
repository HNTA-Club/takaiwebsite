# pnpm version used in both stages. Keep the major version in line with CI
# (.github/workflows/build.yml). Pinned, so a new pnpm release can't break the
# build without a change in this repo.
ARG PNPM_VERSION=11.29.0

# --- STEP 1: Build stage ---
FROM node:24-slim AS builder
ARG PNPM_VERSION

WORKDIR /app

# Enable CI mode to prevent pnpm TTY prompts
ENV CI=true
ENV PNPM_CONFIG_CONFIRM_MODULES_PURGE=false

# Enable Corepack and prepare pnpm with CA certificates installed first
RUN apt-get update && apt-get install -y ca-certificates && \
    corepack enable && corepack prepare pnpm@${PNPM_VERSION} --activate

# Copy manifest, lockfile, and optional workspace config
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml* ./

# Install exactly the versions from pnpm-lock.yaml (fails if the lockfile is out of date)
RUN pnpm install --frozen-lockfile

# Copy remaining source code and run build
COPY . .
RUN pnpm run build

# --- STEP 2: Production runtime ---
FROM node:24-slim AS runner
ARG PNPM_VERSION

WORKDIR /app

ENV CI=true
ENV PNPM_CONFIG_CONFIRM_MODULES_PURGE=false

RUN apt-get update && apt-get install -y ca-certificates && \
    corepack enable && corepack prepare pnpm@${PNPM_VERSION} --activate

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml* ./

# Install only production dependencies
RUN pnpm install --prod --frozen-lockfile

# Copy built files from builder stage
COPY --from=builder /app/dist ./dist

EXPOSE 3000
USER node

CMD ["node", "./dist/server/entry.mjs"]
