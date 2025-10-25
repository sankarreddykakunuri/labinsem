# Stage 1 - build
FROM node:18 AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Stage 2 - production image
FROM node:18-alpine
WORKDIR /app

# Install only runtime production deps (express)
COPY package*.json ./
RUN npm ci --production

# Copy built static files from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/server.js ./server.js

ENV NODE_ENV=production
EXPOSE 5173
CMD ["node", "server.js"]
