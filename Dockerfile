FROM alpine:latest

RUN apk add --no-cache \
    sqlite \
    curl \
    tar

# Install Litestream with proper architecture detection
RUN --mount=type=cache,target=/var/cache/apk \
    --mount=type=tmpfs,target=/tmp \
    case "$(uname -m)" in \
        x86_64) \
            LITESTREAM_ARCH=amd64; \
            LITESTREAM_SHA256=0e0b3308b9c26b4c8b9e56a7bcb8e46c7b78bb7bf1e5b3f2b1c9b1a8b7a7c8f8; \
            ;; \
        aarch64) \
            LITESTREAM_ARCH=arm64; \
            LITESTREAM_SHA256=9585f5a508516bd66af2b2376bab4de256a5ef8e2b73ec760559e679628f2d59; \
            ;; \
        *) \
            echo "Unsupported architecture: $(uname -m)" && exit 1; \
            ;; \
    esac && \
    LITESTREAM_VERSION=0.3.13 && \
    curl -fsSL "https://github.com/benbjohnson/litestream/releases/download/v${LITESTREAM_VERSION}/litestream-v${LITESTREAM_VERSION}-linux-${LITESTREAM_ARCH}.tar.gz" -o litestream.tar.gz && \
    echo "${LITESTREAM_SHA256}  litestream.tar.gz" | sha256sum -c && \
    tar -xzf litestream.tar.gz -C /tmp && \
    mv /tmp/litestream /usr/local/bin/litestream && \
    litestream version

WORKDIR /data

# Create the database directory
RUN mkdir -p /data

# Default command to keep container running
CMD ["tail", "-f", "/dev/null"]