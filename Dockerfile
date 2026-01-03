# Blitz Panel Dockerfile for Coolify Deployment
# https://github.com/ReturnFI/Blitz

FROM python:3.11-slim-bookworm

# Build arguments
ARG TARGETARCH=amd64

# Environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    HYSTERIA_DIR=/etc/hysteria \
    BLITZ_VERSION=2.5.0

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    unzip \
    jq \
    pwgen \
    bc \
    lsof \
    gnupg \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create hysteria directory structure
RUN mkdir -p ${HYSTERIA_DIR}/core/scripts

WORKDIR ${HYSTERIA_DIR}

# Download and extract Blitz release
RUN ARCH=$([ "$TARGETARCH" = "arm64" ] && echo "arm64" || echo "amd64") && \
    curl -L -o /tmp/blitz.zip "https://github.com/ReturnFI/Blitz/releases/download/${BLITZ_VERSION}/Blitz-${ARCH}.zip" && \
    unzip /tmp/blitz.zip -d ${HYSTERIA_DIR} && \
    rm /tmp/blitz.zip

# Clone source code for Python components
RUN curl -L -o /tmp/blitz-src.zip "https://github.com/ReturnFI/Blitz/archive/refs/heads/main.zip" && \
    unzip /tmp/blitz-src.zip -d /tmp && \
    cp -r /tmp/Blitz-main/core/* ${HYSTERIA_DIR}/core/ && \
    cp /tmp/Blitz-main/requirements.txt ${HYSTERIA_DIR}/ && \
    cp /tmp/Blitz-main/config.json ${HYSTERIA_DIR}/ && \
    cp /tmp/Blitz-main/menu.sh ${HYSTERIA_DIR}/ && \
    rm -rf /tmp/blitz-src.zip /tmp/Blitz-main

# Install Python dependencies
RUN pip install --no-cache-dir -r ${HYSTERIA_DIR}/requirements.txt

# Set working directory for web panel
WORKDIR ${HYSTERIA_DIR}/core/scripts/webpanel

# Create .env file template (will be overwritten by docker-compose env)
RUN touch .env

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose web panel port
EXPOSE 28260

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:28260/${ROOT_PATH:-panel}/health || exit 1

# Start the web panel via entrypoint
ENTRYPOINT ["/entrypoint.sh"]
