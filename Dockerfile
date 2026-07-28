ARG BUN_VERSION='1.3'

FROM oven/bun:${BUN_VERSION}-alpine AS build

WORKDIR /app

COPY package.json bun.lock tsconfig.json ./
COPY src ./src

RUN bun install --frozen-lockfile

FROM alpine:3.23

WORKDIR /app

COPY --from=build /usr/local/bin/bun /usr/local/bin/bun
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/package.json ./
COPY --from=build /app/bun.lock ./
COPY --from=build /app/src ./src
COPY --from=build /app/tsconfig.json ./

ARG PG_VERSION='18'

RUN apk add --no-cache \
    ca-certificates \
    libgcc \
    libstdc++ \
    postgresql${PG_VERSION}-client

CMD ["sh", "-c", "pg_isready --dbname=\"$DATABASE_URL\" && pg_dump --version && exec bun run src/index.ts"]
