FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS builder

WORKDIR /usr/src/app

COPY ./package.json ./
# hadolint ignore=DL3016 # pinned in package.json
RUN npm install --global "$(node -p "require('./package.json').packageManager")"
COPY pnpm-lock.yaml pnpm-workspace.yaml ./

RUN --mount=type=cache,target=/root/.local/share/pnpm/store pnpm install --frozen-lockfile --prod

FROM gcr.io/distroless/nodejs26-debian13:nonroot@sha256:1999add58ac3e8267655ac284abb7a518edd4bc39c2d41fa77beb50844421661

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
