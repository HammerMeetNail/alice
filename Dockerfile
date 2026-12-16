FROM docker.io/library/golang:1.25-alpine@sha256:1ae0735f00daffa3aaf1363a5184c0d2dc55c78e3db4ec70241cdac97bf84b59 AS build

# CMD_PATH selects which binary to build (default: coordination server).
# Override with --build-arg CMD_PATH=cmd/mcp-server or cmd/edge-agent.
ARG CMD_PATH=cmd/server

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -o /out/alice-bin ./${CMD_PATH}

FROM docker.io/library/alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

RUN adduser -D -u 10001 alice

WORKDIR /app

COPY --from=build /out/alice-bin /app/alice-bin

USER alice

EXPOSE 8080

ENTRYPOINT ["/app/alice-bin"]
