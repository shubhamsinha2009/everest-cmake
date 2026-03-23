# syntax=docker/dockerfile:1
FROM ghcr.io/everest/everest-ci/dev-env-base:v1.5.4

USER root

# Install Essential Build Tools and Framework Dependencies (from everest-core)
RUN dpkg --add-architecture arm64 && \
    apt-get update && apt-get install -y \
    autoconf-archive \
    libtool \
    pkg-config \
    libyaml-dev \
    protobuf-compiler \
    libsystemd-dev \
    libnl-3-dev \
    libgtest-dev \
    tmux \
    chrpath \
    cpio \
    diffstat \
    gawk \
    wget \
    zstd \
    liblz4-tool \
    file \
    locales \
    gcc-aarch64-linux-gnu \
    g++-aarch64-linux-gnu \
    binutils-aarch64-linux-gnu \
    rauc \
    squashfs-tools \
    p7zip-full \
    mtools \
    e2fsprogs \
    python3-dev \
    python3-venv \
    libpython3-dev \
    libpython3-dev:arm64 \
    && sed -i -e 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && dpkg-reconfigure --frontend=noninteractive locales \
    && update-locale LANG=en_US.UTF-8

ENV LANG en_US.UTF-8

# 1. Install libgpiod 2.0.1 (Required by everest-chargebyte)
RUN git clone --depth 1 -b v2.0.1 git://git.kernel.org/pub/scm/libs/libgpiod/libgpiod.git /tmp/libgpiod \
    && cd /tmp/libgpiod \
    && ./autogen.sh --enable-bindings-cxx \
    && make -j$(nproc) install \
    && ldconfig \
    && rm -rf /tmp/libgpiod

# 2. Install sigslot (Required by everest-chargebyte)
RUN git clone --depth 1 -b v1.2.3 https://github.com/palacaze/sigslot.git /tmp/sigslot \
    && cd /tmp/sigslot \
    && mkdir build && cd build \
    && cmake -DSIGSLOT_COMPILE_EXAMPLES=OFF -DSIGSLOT_COMPILE_TESTS=OFF .. \
    && make install \
    && rm -rf /tmp/sigslot

# 3. Install ra-utils (Required by CbChargeSOMDriver)
RUN git clone --depth 1 -b v0.8.1 https://github.com/chargebyte/ra-utils.git /tmp/ra-utils \
    && cd /tmp/ra-utils \
    && mkdir build && cd build \
    && cmake .. \
    && make install \
    && rm -rf /tmp/ra-utils

# libsocketcan (Required by InfypowerDCSupply)
RUN git clone --depth 1 -b v0.0.12 https://github.com/linux-can/libsocketcan.git /tmp/libsocketcan \
    && cd /tmp/libsocketcan \
    && ./autogen.sh \
    && mkdir build && cd build \
    && ../configure \
    && make -j$(nproc) install \
    && ldconfig \
    && rm -rf /tmp/libsocketcan

# EVerest Development Tool Dependencies
RUN pip install --break-system-packages nanopb==0.4.9.1

# Set up the docker user (matching host UID/GID)
ARG USERNAME=docker
ARG USER_UID=1000
ARG USER_GID=1000
RUN apt-get update && apt-get install -y sudo \
    && groupmod --gid ${USER_GID} ${USERNAME} || true && \
    usermod --uid ${USER_UID} --gid ${USER_GID} ${USERNAME} || true && \
    usermod -aG dialout ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# Pre-create all necessary cache directories and set ownership of the entire home
RUN mkdir -p /home/${USERNAME}/.cache/cpm /home/${USERNAME}/.cache/pip \
    && chown -R ${USER_UID}:${USER_GID} /home/${USERNAME}

ENV PATH="/home/docker/.local/bin:${PATH}"

USER ${USERNAME}
WORKDIR /workspace

# Enable command line completion for devrd
RUN echo "if [ -f /workspace/repos/everest-core/applications/devrd/devrd-completion.bash ]; then source /workspace/repos/everest-core/applications/devrd/devrd-completion.bash; fi" >> ${HOME}/.bashrc
