# =====================================================
# Clip2Cook Backend — Production Dockerfile
# Build context: root of project (backkk/)
# =====================================================

# Stage 1: Builder — install dependencies
FROM node:18-alpine AS builder

# Install system dependencies for FFmpeg and native modules
RUN apk add --no-cache \
    ffmpeg \
    python3 \
    make \
    g++ \
    libc6-compat

WORKDIR /app

# Copy package files from both modules
COPY backend/package*.json ./
COPY videoDownloader/package*.json ./videoDownloader/

# Install dependencies
RUN npm ci --only=production && \
    cd videoDownloader && npm ci --only=production

# Stage 2: Production — minimal runtime image
FROM node:18-alpine AS production

# Install runtime dependencies only
RUN apk add --no-cache \
    ffmpeg \
    dumb-init

# Create non-root user for security
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

WORKDIR /app

# Copy node_modules from builder
COPY --from=builder --chown=nodejs:nodejs /app/node_modules ./node_modules
COPY --from=builder --chown=nodejs:nodejs /app/videoDownloader/node_modules ./videoDownloader/node_modules

# Copy application source
COPY --chown=nodejs:nodejs backend/ ./
COPY --chown=nodejs:nodejs videoDownloader/ ./videoDownloader/

# Create necessary data directories
RUN mkdir -p /app/data/cache /app/data/users /tmp/clip2cook && \
    chown -R nodejs:nodejs /app/data /tmp/clip2cook

# Switch to non-root user
USER nodejs

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3000/health', (res) => { process.exit(res.statusCode === 200 ? 0 : 1) })"

EXPOSE 3000

# Use dumb-init to handle signals properly (PID 1 + graceful shutdown)
ENTRYPOINT ["dumb-init", "--"]
CMD ["npm", "start"]