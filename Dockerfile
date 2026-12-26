# Build stage
FROM golang:1.27.5-alpine3.25 AS builder
WORKDIR /app
COPY . .
RUN go build -o main main.go

# Use the upstream CLI image, which includes the PostgreSQL database driver.
FROM migrate/migrate:v4.20.1 AS migrate

# Run stage
FROM alpine:3.25
WORKDIR /app
COPY --from=builder /app/main .
COPY --from=migrate /usr/local/bin/migrate ./migrate
COPY start.sh .
COPY wait-for.sh .
COPY db/migration ./migration
RUN chmod +x /app/start.sh /app/wait-for.sh

EXPOSE 8080
CMD [ "/app/main" ]
ENTRYPOINT [ "/app/start.sh" ]
