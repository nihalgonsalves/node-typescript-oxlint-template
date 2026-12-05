FROM node:26-slim AS builder

WORKDIR /usr/src/app

COPY ./package.json ./
# hadolint ignore=DL3016 # pinned in package.json
RUN npm install --global "$(node -p "require('./package.json').packageManager")"
COPY pnpm-lock.yaml pnpm-workspace.yaml ./

RUN --mount=type=cache,target=/root/.local/share/pnpm/store pnpm install --frozen-lockfile

FROM gcr.io/distroless/nodejs26-debian13:nonroot@sha256:ffa8a7545403036c94ec76674b5dbac2d425af2d679147cdf3e30180071487b7

WORKDIR /opt/app

COPY --from=builder /usr/src/app/node_modules ./node_modules
COPY pnpm-lock.yaml pnpm-workspace.yaml tsconfig.json ./
COPY src/ ./src/

ARG COMMIT_SHA=""
ENV COMMIT_SHA=$COMMIT_SHA

ENV NODE_ENV=production

# hadolint ignore=DL3066 # `nonroot` image, `nonroot` USER
USER nonroot
EXPOSE 4000

CMD ["--enable-source-maps", "./src/index.ts"]
