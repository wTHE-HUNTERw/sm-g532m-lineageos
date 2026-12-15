FROM ubuntu:18.04

ENV DEBIAN_FRONTEND=noninteractive
ENV LC_ALL=C
ENV LANG=C

ARG USER_ID=1000
ARG GROUP_ID=1000
ARG USERNAME=builder

# Install LineageOS 14.1 (Android 7.1.2) build dependencies + Python 2.7 (for AOSP) + Python 3.8 (for repo)
RUN apt-get update && apt-get install -y --no-install-recommends \
    bc \
    bison \
    bsdmainutils \
    build-essential \
    ca-certificates \
    ccache \
    curl \
    flex \
    g++-multilib \
    gcc-multilib \
    git \
    gnupg \
    gperf \
    imagemagick \
    lib32ncurses5-dev \
    lib32readline-dev \
    lib32z1-dev \
    liblz4-tool \
    libncurses5-dev \
    libsdl1.2-dev \
    libssl-dev \
    libwxgtk3.0-dev \
    libxml2 \
    libxml2-utils \
    locales \
    lzop \
    openjdk-8-jdk \
    pngcrush \
    python \
    python2.7 \
    python3 \
    python3.8 \
    rsync \
    schedtool \
    squashfs-tools \
    sudo \
    unzip \
    wget \
    xsltproc \
    zip \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# Install git-lfs (required by LineageOS external/chromium-webview/prebuilt/*)
RUN apt-get update && apt-get install -y --no-install-recommends git-lfs \
    && git lfs install --system \
    && rm -rf /var/lib/apt/lists/*

# Ensure 'python' points to Python 2.7 (required by LineageOS 14.1 build system)
RUN ln -sf /usr/bin/python2.7 /usr/bin/python

# Fix OpenJDK 8 TLS policy for Jack server (required by grandppltedx patches/install.sh)
# Removes TLSv1 and TLSv1.1 from jdk.tls.disabledAlgorithms
RUN python3.8 -c '\
p = "/etc/java-8-openjdk/security/java.security"; \
txt = open(p).read(); \
txt = txt.replace("TLSv1, TLSv1.1, ", "").replace("TLSv1.1, ", "").replace("TLSv1, ", ""); \
open(p, "w").write(txt)' \
    && grep -A 3 "^jdk.tls.disabledAlgorithms=" /etc/java-8-openjdk/security/java.security

# Install Google repo tool pinned to python3.8
RUN curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o /usr/local/bin/repo \
    && sed -i '1s|^#!/usr/bin/env python3$|#!/usr/bin/python3.8|' /usr/local/bin/repo \
    && chmod a+rx /usr/local/bin/repo

# Configure JAVA_HOME for OpenJDK 8
ENV JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
ENV PATH="${JAVA_HOME}/bin:${PATH}"

# Create non-root builder user matching host UID/GID to avoid permission issues
RUN groupadd -g ${GROUP_ID} -o ${USERNAME} \
    && useradd -m -u ${USER_ID} -g ${GROUP_ID} -o -s /bin/bash ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER ${USERNAME}
WORKDIR /workspace/src

# Default git identity for repo sync (can be overridden by mounting ~/.gitconfig or env)
RUN git config --global user.name "LineageOS Builder" \
    && git config --global user.email "builder@localhost" \
    && git config --global color.ui auto

ENV USE_CCACHE=1
ENV CCACHE_EXEC=/usr/bin/ccache
ENV CCACHE_DIR=/workspace/ccache
ENV CCACHE_COMPRESS=1
ENV JACK_SERVER_VM_ARGUMENTS="-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx4g"
ENV ANDROID_JACK_VM_ARGS="-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx4g"

CMD ["/bin/bash"]
