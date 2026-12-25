FROM docker.io/library/golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build

# CMD_PATH selects which binary to build (default: coordination server).
# Override with --build-arg CMD_PATH=cmd/mcp-server or cmd/edge-agent.
ARG CMD_PATH=cmd/server

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -o /out/alice-bin ./${CMD_PATH}

FROM docker.io/library/alpine:3.20@sha256:d9e853e87e55526f6b2917df91a2115c36dd7c696a35be12163d44e6e2a4b6bc

RUN adduser -D -u 10001 alice

WORKDIR /app

COPY --from=build /out/alice-bin /app/alice-bin

USER alice

EXPOSE 8080

ENTRYPOINT ["/app/alice-bin"]
