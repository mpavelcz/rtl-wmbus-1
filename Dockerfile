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

ENV FREQUENCY=868.95M
ENV SAMPLE_RATE=1600000

ENTRYPOINT ["sh", "-c", "pkill -9 rtl_433 2>/dev/null; sleep 1; rtl_sdr -f $FREQUENCY -s $SAMPLE_RATE - 2>/dev/null | rtl_wmbus"]
