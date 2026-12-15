# syntax=docker/dockerfile:1

# The web bundle is platform-independent, so build it natively on the runner.
FROM --platform=$BUILDPLATFORM node:20-alpine AS web
WORKDIR /web
COPY server/app/package.json server/app/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY server/app/ ./
RUN npm run build

# Build Go natively and cross-compile for the target platform instead of
# running the compiler under QEMU emulation.
FROM --platform=$BUILDPLATFORM golang:1.23-alpine AS build
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
WORKDIR /go/src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
COPY --from=web /web/dist ./server/app/dist
ENV CGO_ENABLED=0
RUN GOOS=$TARGETOS GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
    go build -o /openbooks ./cmd/openbooks

FROM gcr.io/distroless/static-debian12 AS app
WORKDIR /app
COPY --from=build /openbooks .

EXPOSE 80
VOLUME [ "/books" ]
ENV BASE_PATH=/

ENTRYPOINT ["./openbooks", "server", "--dir", "/books", "--port", "80"]