# 1. Install dependencies for seller-ui only
FROM node:20-alpine AS deps
WORKDIR /app

# Install pnpm 10.25.0 to match local version
RUN corepack enable && corepack prepare pnpm@10.25.0 --activate

# Copy workspace files
COPY pnpm-workspace.yaml ./
COPY package.json ./
COPY pnpm-lock.yaml ./
COPY apps/seller-ui/package.json ./apps/seller-ui/
COPY packages ./packages

# Install dependencies with frozen lockfile
RUN pnpm install --frozen-lockfile

# 2. Build the app
FROM node:20-alpine AS builder
WORKDIR /app

# Install pnpm 10.25.0
RUN corepack enable && corepack prepare pnpm@10.25.0 --activate

# Copy dependencies
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/apps/seller-ui/node_modules ./apps/seller-ui/node_modules
COPY --from=deps /app/packages ./packages

# Copy workspace configuration
COPY pnpm-workspace.yaml ./
COPY package.json ./
COPY pnpm-lock.yaml ./
COPY nx.json ./
COPY tsconfig.base.json ./

# Copy Prisma schema
COPY prisma ./prisma

# Copy seller-ui source code
COPY apps/seller-ui ./apps/seller-ui

# Build environment variables
ENV NODE_ENV=production
ENV NX_DAEMON=false
ENV NX_SKIP_NX_CACHE=true
ENV NEXT_TELEMETRY_DISABLED=1
ENV NEXT_PUBLIC_SERVER_URI=https://shondhane.com
ENV NEXT_PUBLIC_CHATTING_WEBSOCKET_URI=wss://shondhane.com/ws-chatting
ENV NEXT_PUBLIC_USER_UI_LINK=https://shondhane.com

# Generate Prisma client
RUN npx prisma generate

# Build using pnpm
WORKDIR /app/apps/seller-ui
RUN pnpm run build

# 3. Production image
FROM node:20-alpine AS runner

RUN apk add --no-cache dumb-init
WORKDIR /app

RUN addgroup -g 1001 -S nodejs && adduser -S nextjs -u 1001

# Copy standalone output
COPY --from=builder --chown=nextjs:nodejs /app/apps/seller-ui/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/apps/seller-ui/.next/static ./apps/seller-ui/.next/static
COPY --from=builder --chown=nextjs:nodejs /app/apps/seller-ui/public ./apps/seller-ui/public

RUN chown -R nextjs:nodejs /app
USER nextjs

EXPOSE 3001
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3001
ENV HOSTNAME="0.0.0.0"

ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "apps/seller-ui/server.js"]