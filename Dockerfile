# Shared multi-stage Dockerfile for all Orbis NestJS services
# Usage: docker build --build-arg APP_NAME=orbis-api-gateway -t orbis-api-gateway .

ARG NODE_VERSION=22-alpine

# ─── Stage 1: Install dependencies ─────────────────────────────
FROM node:${NODE_VERSION} AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# ─── Stage 2: Build ────────────────────────────────────────────
FROM node:${NODE_VERSION} AS build
WORKDIR /app
ARG APP_NAME
COPY package.json package-lock.json nx.json tsconfig.base.json tsconfig.json ./
COPY node_modules ./node_modules
RUN npm ci
COPY apps/ ./apps/
COPY libs/ ./libs/
RUN npx nx build ${APP_NAME} --configuration=production

# ─── Stage 3: Production image ─────────────────────────────────
FROM node:${NODE_VERSION} AS production
WORKDIR /app
ENV NODE_ENV=production

ARG APP_NAME
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist/apps/${APP_NAME} ./dist

EXPOSE 3000
CMD ["node", "dist/main.js"]
