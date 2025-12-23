# ---- Dependencies Stage ----
FROM node:20-alpine AS deps
WORKDIR /app

# Install pnpm 10.25.0 to match local version
RUN corepack enable && corepack prepare pnpm@10.25.0 --activate

# Copy workspace files
COPY pnpm-workspace.yaml ./
COPY package.json ./
COPY pnpm-lock.yaml ./
COPY apps/admin-ui/package.json ./apps/admin-ui/
COPY packages ./packages

# Install dependencies with workspace awareness
RUN pnpm install --frozen-lockfile

# ---- Build Stage ----
FROM node:20-alpine AS builder
WORKDIR /app

# Install pnpm 10.25.0
RUN corepack enable && corepack prepare pnpm@10.25.0 --activate

# Copy dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/apps/admin-ui/node_modules ./apps/admin-ui/node_modules
COPY --from=deps /app/packages ./packages

# Copy workspace configuration
COPY pnpm-workspace.yaml ./
COPY package.json ./
COPY pnpm-lock.yaml ./
COPY nx.json ./
COPY tsconfig.base.json ./

# Copy Prisma schema
COPY prisma ./prisma

# Copy admin-ui source code
COPY apps/admin-ui ./apps/admin-ui

# Build environment variables
ENV NODE_ENV=production
ENV NX_DAEMON=false
ENV NX_SKIP_NX_CACHE=true
ENV NEXT_TELEMETRY_DISABLED=1
ENV NEXT_PUBLIC_SERVER_URI=https://shondhane.com
ENV NEXT_PUBLIC_SOCKET_URI=wss://shondhane.com/ws-loggers
ENV NEXT_PUBLIC_USER_UI_LINK=https://shondhane.com

# Generate Prisma client
RUN npx prisma generate

# Build using pnpm to respect workspace
WORKDIR /app/apps/admin-ui
RUN pnpm run build

# ---- Production Stage ----
FROM node:20-alpine AS production

RUN apk add --no-cache dumb-init
WORKDIR /app

RUN addgroup -g 1001 -S nodejs && adduser -S nextjs -u 1001

# Copy standalone output
COPY --from=builder --chown=nextjs:nodejs /app/apps/admin-ui/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/apps/admin-ui/.next/static ./apps/admin-ui/.next/static
COPY --from=builder --chown=nextjs:nodejs /app/apps/admin-ui/public ./apps/admin-ui/public

RUN chown -R nextjs:nodejs /app
USER nextjs

EXPOSE 3002
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3002
ENV HOSTNAME="0.0.0.0"

ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "apps/admin-ui/server.js"]