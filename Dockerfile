# Build stage
FROM alpine:3.19 AS builder

RUN apk add --no-cache \
    gcc \
    musl-dev \
    make \
    git

WORKDIR /app
COPY . .

RUN make release

# Runtime stage
FROM alpine:3.19

RUN apk add --no-cache \
    rtl-sdr

WORKDIR /app

COPY --from=builder /app/build/rtl_wmbus /usr/local/bin/rtl_wmbus

ENTRYPOINT ["rtl_wmbus"]
