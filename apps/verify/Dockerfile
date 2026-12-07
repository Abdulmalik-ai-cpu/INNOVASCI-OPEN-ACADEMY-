# Dockerfile for verify (Public Website)
FROM node:20-alpine AS base

# Install pnpm
RUN npm install -g pnpm@9.1.0

# Set working directory
WORKDIR /app

# Copy package files
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/verify/package.json ./apps/verify/
COPY packages/ui/package.json ./packages/ui/
COPY packages/auth/package.json ./packages/auth/
COPY packages/schema-types/package.json ./packages/schema-types/
COPY packages/config/package.json ./packages/config/

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy source code
COPY . .

# Build all packages
RUN pnpm --filter @innovasci/verify... build

# Production stage
FROM node:20-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production

# Copy built files
COPY --from=base /app/apps/verify/.next ./.next
COPY --from=base /app/apps/verify/package.json ./package.json
COPY --from=base /app/apps/verify/next.config.js ./next.config.js
COPY --from=base /app/apps/verify/public ./public
COPY --from=base /app/node_modules ./node_modules

EXPOSE 3000

CMD ["node", "node_modules/next/dist/bin/next", "start", "-p", "3000"]