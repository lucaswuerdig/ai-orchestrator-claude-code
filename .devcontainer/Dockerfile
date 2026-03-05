FROM node:20-bookworm-slim

ARG TZ=America/Sao_Paulo
ARG CLAUDE_CODE_VERSION=latest

# System deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl sudo ca-certificates gnupg \
    ripgrep fd-find jq tree bat htop unzip wget \
    iptables ipset \
    make gcc g++ \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Go (latest stable)
ARG GO_VERSION=1.22.5
RUN wget -q "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -O /tmp/go.tar.gz \
    && tar -C /usr/local -xzf /tmp/go.tar.gz \
    && rm /tmp/go.tar.gz

ENV PATH="/usr/local/go/bin:/home/dev/go/bin:${PATH}"
ENV GOPATH="/home/dev/go"

# Claude Code CLI
RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}

# Non-root user
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=$USER_UID
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m -s /bin/bash $USERNAME \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Go tools (as dev user)
USER $USERNAME
RUN go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest \
    && go install github.com/pressly/goose/v3/cmd/goose@latest

# Firewall script
USER root
COPY init-firewall.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/init-firewall.sh

USER $USERNAME
WORKDIR /workspace
