
FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Jakarta

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    sudo \
    vim \
    nano \
    curl \
    wget \
    git \
    ca-certificates \
    net-tools \
    iputils-ping \
    dnsutils \
    htop \
    unzip \
    zip \
    tar \
    python3 \
    python3-pip \
    python3-venv \
    build-essential \
    nodejs \
    npm \
    procps \
    less \
    tmux \
    rsync \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /run/sshd /var/run/sshd

COPY start.sh /start.sh

RUN chmod +x /start.sh

EXPOSE 2222

ENTRYPOINT ["/start.sh"]
