# syntax=docker/dockerfile:1

FROM node:20-alpine AS web
WORKDIR /web
COPY server/app/package.json server/app/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY server/app/ ./
RUN npm run build

FROM golang:1.23-alpine AS build
WORKDIR /go/src
COPY . .
COPY --from=web /web/dist ./server/app/dist
ENV CGO_ENABLED=0
RUN go mod download
RUN go build -o /openbooks ./cmd/openbooks

FROM gcr.io/distroless/static-debian12 AS app
WORKDIR /app
COPY --from=build /openbooks .

EXPOSE 80
VOLUME [ "/books" ]
ENV BASE_PATH=/

ENTRYPOINT ["./openbooks", "server", "--dir", "/books", "--port", "80"]