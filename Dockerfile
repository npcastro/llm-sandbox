FROM debian:bookworm-slim

# skip all questions on setup
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    build-essential \
    bundler \
    ca-certificates \
    curl \
    dnsutils \
    git \
    gosu \
    gzip \
    iproute2 \
    ipset \
    iptables \
    jq \
    libffi-dev \
    libpq-dev \
    libyaml-dev \
    nodejs \
    npm \
    openssh-client \
    ripgrep \
    ruby \
    ruby-dev \
    socat \
    tar \
    tini \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# Setup user with macOS-matching UID/GID for clean bind mount permissions
ARG USERNAME=agent
RUN groupadd -g 20 -o "${USERNAME}" \
    && useradd -m -s /bin/bash -u 501 -g 20 "${USERNAME}"

WORKDIR /home/${USERNAME}/workspace
RUN chown "${USERNAME}:${USERNAME}" /home/${USERNAME}/workspace

# Setup Claude Code
RUN npm install -g @anthropic-ai/claude-code

# Firewall and entrypoint
COPY allowed-domains.txt /etc/firewall/allowed-domains.txt
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENV CONTAINER_USER="${USERNAME}"

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
CMD ["bash", "-l"]
