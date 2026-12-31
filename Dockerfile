
# ==================================
# Stage 1: Builder
# ==================================

FROM node:22-alpine AS builder

WORKDIR /app

# Copy dependency manifests
COPY package*.json ./

# Install all dependencies
RUN npm ci

# Copy application source code
COPY src/ ./src/
COPY public/ ./public/


# ==================================
# Stage 2: Production
# ==================================

FROM node:22-alpine AS production

WORKDIR /app

# Copy package manifests
COPY package*.json ./

# Install production dependencies only
RUN npm ci --omit=dev && npm cache clean --force

# Copy application from builder stage
COPY --from=builder /app/src ./src
COPY --from=builder /app/public ./public

# Run as non-root user
USER node

EXPOSE 3000

CMD ["node", "src/server.js"]
