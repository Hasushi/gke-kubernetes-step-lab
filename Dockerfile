FROM golang:1.24-alpine AS build

WORKDIR /src

ARG APP_VERSION=dev

COPY go.mod ./
RUN go mod download

COPY app ./app

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -trimpath -ldflags="-s -w -X main.version=${APP_VERSION}" \
    -o /out/server ./app

FROM gcr.io/distroless/static-debian12:nonroot

WORKDIR /

COPY --from=build /out/server /server

USER nonroot:nonroot

ENV PORT=8080
EXPOSE 8080

ENTRYPOINT ["/server"]
