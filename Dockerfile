# Build stage
FROM golang:1.27.5-alpine3.25 AS builder
WORKDIR /app
COPY . .
RUN go build -o main main.go
RUN go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@v4.20.1

# Run stage
FROM alpine:3.25
WORKDIR /app
COPY --from=builder /app/main .
COPY --from=builder /go/bin/migrate ./migrate
COPY start.sh .
COPY wait-for.sh .
COPY db/migration ./migration
RUN chmod +x /app/start.sh /app/wait-for.sh

EXPOSE 8080
CMD [ "/app/main" ]
ENTRYPOINT [ "/app/start.sh" ]
