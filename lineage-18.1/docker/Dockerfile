FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    USE_CCACHE=1 \
    CCACHE_EXEC=/usr/bin/ccache \
    CCACHE_DIR=/workspace/ccache

RUN apt-get update && apt-get install -y --no-install-recommends \
    bc \
    bison \
    build-essential \
    ca-certificates \
    ccache \
    cpio \
    curl \
    file \
    flex \
    g++-multilib \
    gcc-multilib \
    git \
    git-lfs \
    gnupg \
    gperf \
    imagemagick \
    kmod \
    less \
    lib32ncurses5-dev \
    lib32readline-dev \
    lib32z1-dev \
    libelf-dev \
    liblz4-tool \
    libncurses5 \
    libncurses5-dev \
    libsdl1.2-dev \
    libssl-dev \
    libxml2 \
    libxml2-utils \
    locales \
    lzop \
    nano \
    openjdk-11-jdk \
    pkg-config \
    pngcrush \
    python2 \
    python3 \
    python-is-python3 \
    rsync \
    schedtool \
    squashfs-tools \
    sudo \
    unzip \
    vim \
    wget \
    xsltproc \
    xz-utils \
    zip \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/* \
    && git lfs install --system

# Instalar herramienta oficial 'repo'
RUN curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o /usr/local/bin/repo \
    && chmod a+x /usr/local/bin/repo

ARG UID=1000
ARG GID=1000
ARG USERNAME=builder

RUN groupadd -g ${GID} -o ${USERNAME} \
    && useradd -m -u ${UID} -g ${GID} -o -s /bin/bash ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN mkdir -p /workspace/src /workspace/ccache /workspace/releases \
    && chown -R ${UID}:${GID} /workspace

USER ${USERNAME}
WORKDIR /workspace/src

RUN git config --global user.name "SM-G532M Builder" \
    && git config --global user.email "builder@sm-g532m.local" \
    && git config --global color.ui false \
    && git config --global core.autocrlf false

CMD ["/bin/bash"]
