# --- Build stage ---
FROM node:24-slim AS build
RUN corepack enable
WORKDIR /app

COPY pnpm-workspace.yaml pnpm-lock.yaml package.json ./
COPY packages/core/package.json packages/core/
COPY apps/backend/package.json apps/backend/
COPY apps/frontend/package.json apps/frontend/

RUN pnpm install --frozen-lockfile

COPY . .
RUN pnpm run build:packages

# --- Production stage ---
FROM node:24-slim
RUN corepack enable
WORKDIR /app

COPY pnpm-workspace.yaml pnpm-lock.yaml package.json ./
COPY packages/core/package.json packages/core/
COPY apps/backend/package.json apps/backend/
COPY apps/frontend/package.json apps/frontend/

RUN pnpm install --frozen-lockfile --prod --ignore-scripts \
 && rm -rf /root/.cache

COPY --from=build /app/packages/core/build/ packages/core/build/
COPY apps/backend/ apps/backend/

USER node
ENV NODE_ENV=production
ENV PORT=9000
EXPOSE 9000

CMD ["node", "apps/backend/express.js"]
