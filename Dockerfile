# ==============================================================================
# SCL Open-Source EDA Toolchain (0.8 um CP8D & 1.2 um C1D CMOS PDKs)
# ==============================================================================
# Public, NDA-safe Docker image containing ONLY open-source EDA tools and
# runtime PDK integration scripts. Proprietary SCL PDK archives downloaded from
# https://verify.echiphub.in/ are NEVER baked into this image; mount them at
# runtime under /pdks_zip (see README.md and docker-compose.yml).
#
# Target: Ubuntu 22.04 LTS (linux/amd64) - runs natively on x86_64 Linux/Windows
# and via Rosetta 2 on Apple Silicon macOS.
#
# Included Open-Source EDA Toolchain:
#   - Digital: Icarus Verilog 11.0, GTKWave, Yosys, OpenLane 2023.09.07,
#              OpenROAD (PnR + OpenSTA + OpenRCX), KLayout 0.30.7
#   - Analog:  Xschem 3.4.8+, Ngspice 45.2, Magic 8.3.720, Netgen 1.5.337,
#              KLayout 0.30.7
#   - GUI:     Browser-accessible desktop via noVNC (port 6080) + X11 support
# ==============================================================================

FROM --platform=linux/amd64 ubuntu:22.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive
ARG JOBS=4

# Versions
ARG NGSPICE_VERSION=45.2
ARG MAGIC_TAG=8.3.720
ARG NETGEN_TAG=1.5.337
ARG XSCHEM_COMMIT=e21a076c3f2de0c9360264219c7241e476522c87

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    wget \
    git \
    autoconf \
    automake \
    libtool \
    bison \
    flex \
    m4 \
    gawk \
    csh \
    tcsh \
    python3 \
    tcl-dev \
    tk-dev \
    libcairo2-dev \
    libx11-dev \
    libxpm-dev \
    libxrender-dev \
    libxcb1-dev \
    libx11-xcb-dev \
    libxcb-render0-dev \
    libxaw7-dev \
    libxmu-dev \
    libxt-dev \
    libxft-dev \
    libjpeg-dev \
    libreadline-dev \
    libfftw3-dev \
    libncurses-dev \
    libglu1-mesa-dev \
    mesa-common-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/build

# 1. Build Ngspice 45.2 (with X11, XSPICE, CIDER, OpenMP, Readline)
RUN curl -fsSL "https://sourceforge.net/projects/ngspice/files/ng-spice-rework/old-releases/${NGSPICE_VERSION}/ngspice-${NGSPICE_VERSION}.tar.gz/download" \
        -o ngspice.tar.gz \
    && tar -xzf ngspice.tar.gz \
    && cd "ngspice-${NGSPICE_VERSION}" \
    && mkdir -p release && cd release \
    && ../configure \
        --prefix=/opt/eda \
        --with-x \
        --enable-xspice \
        --enable-cider \
        --enable-openmp \
        --with-readline=yes \
        --disable-debug \
    && make -j"${JOBS}" \
    && make install \
    && cd /tmp/build && rm -rf "ngspice-${NGSPICE_VERSION}" ngspice.tar.gz

# 2. Build Xschem (3.4.8+)
RUN git clone https://github.com/StefanSchippers/xschem.git \
    && cd xschem \
    && git checkout "${XSCHEM_COMMIT}" \
    && ./configure --prefix=/opt/eda \
    && make -j"${JOBS}" \
    && make install \
    && cd /tmp/build && rm -rf xschem

# 3. Build Magic 8.3.720 (for post-layout PEX & custom layout)
RUN git clone --depth 1 --branch "${MAGIC_TAG}" https://github.com/RTimothyEdwards/magic.git \
    && cd magic \
    && ./configure --prefix=/opt/eda --with-cairo \
    && make -j"${JOBS}" \
    && make install \
    && cd /tmp/build && rm -rf magic

# 4. Build Netgen 1.5.337 (bonus LVS tool)
RUN git clone --depth 1 --branch "${NETGEN_TAG}" https://github.com/RTimothyEdwards/netgen.git \
    && cd netgen \
    && ./configure --prefix=/opt/eda \
    && make -j"${JOBS}" \
    && make install \
    && cd /tmp/build && rm -rf netgen

# ==============================================================================
# Stage 2: Lean Runtime Image
# ==============================================================================
FROM --platform=linux/amd64 ubuntu:22.04

LABEL org.opencontainers.image.title="SCL Open-Source EDA Toolchain (0.8um CP8D & 1.2um C1D)"
LABEL org.opencontainers.image.description="Open-source analog and digital ASIC EDA container for SCL 0.8um and 1.2um MPW flows (mount PDKs at runtime)."
LABEL org.opencontainers.image.licenses="Apache-2.0"

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

ARG KLAYOUT_VERSION=0.30.7-1
ARG OPENROAD_RELEASE=2024-12-14
ARG OPENROAD_DEB=openroad_2.0-17598-ga008522d8_amd64-ubuntu-22.04.deb
ARG OPENLANE_TAG=2023.09.07

# Install runtime dependencies, digital CLI tools, and lightweight noVNC desktop
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    git \
    unzip \
    zip \
    make \
    gawk \
    csh \
    tcsh \
    nano \
    vim \
    less \
    tree \
    procps \
    python3 \
    python3-pip \
    python3-tk \
    python3-yaml \
    python3-click \
    tcl \
    tk \
    tcllib \
    tcl-tclreadline \
    iverilog \
    gtkwave \
    yosys \
    graphviz \
    xdot \
    ghostscript \
    libcairo2 \
    libx11-6 \
    libxpm4 \
    libxrender1 \
    libxcb1 \
    libx11-xcb1 \
    libxcb-render0 \
    libxaw7 \
    libxmu6 \
    libxt6 \
    libxft2 \
    libjpeg8 \
    libreadline8 \
    libfftw3-double3 \
    libncurses6 \
    libglu1-mesa \
    libgl1 \
    libgomp1 \
    libgfortran5 \
    tigervnc-standalone-server \
    tigervnc-common \
    novnc \
    websockify \
    fluxbox \
    xterm \
    dbus-x11 \
    x11-utils \
    fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

# Install official KLayout 0.30.7 for Ubuntu 22.04
RUN curl -fsSL "https://www.klayout.org/downloads/Ubuntu-22/klayout_${KLAYOUT_VERSION}_amd64.deb" -o /tmp/klayout.deb \
    && apt-get update \
    && apt-get install -y --no-install-recommends /tmp/klayout.deb \
    && rm -f /tmp/klayout.deb \
    && rm -rf /var/lib/apt/lists/*

# Install official OpenROAD (includes OpenSTA & OpenRCX) for Ubuntu 22.04
RUN curl -fsSL "https://github.com/Precision-Innovations/OpenROAD/releases/download/${OPENROAD_RELEASE}/${OPENROAD_DEB}" -o /tmp/openroad.deb \
    && apt-get update \
    && apt-get install -y --no-install-recommends /tmp/openroad.deb \
    && rm -f /tmp/openroad.deb \
    && rm -rf /var/lib/apt/lists/*

# Copy compiled analog/PEX EDA tools from builder stage
COPY --from=builder /opt/eda /opt/eda

# Install OpenLane 1.0 (tag 2023.09.07 - SCL validated release) directly inside container
RUN git clone --depth 1 --branch "${OPENLANE_TAG}" https://github.com/The-OpenROAD-Project/OpenLane.git /opt/OpenLane \
    && rm -rf /opt/OpenLane/.git \
    && pip3 install --no-cache-dir rich pyyaml click

# Provide `sta` wrapper if OpenROAD deb did not ship a standalone `sta` binary
RUN if ! command -v sta >/dev/null 2>&1; then \
        printf '#!/usr/bin/env bash\nexec openroad -no_init "$@"\n' > /usr/local/bin/sta && \
        chmod +x /usr/local/bin/sta; \
    fi

# Copy helper scripts & entrypoint
COPY scripts/ /usr/local/bin/
RUN chmod +x /usr/local/bin/*.sh /usr/local/bin/*.py \
    && ln -sf /usr/local/bin/scl-pdk-setup.sh /usr/local/bin/scl-pdk-setup \
    && ln -sf /usr/local/bin/scl-env.sh /usr/local/bin/scl-env \
    && ln -sf /usr/local/bin/scl-drc.sh /usr/local/bin/scl-drc \
    && ln -sf /usr/local/bin/scl-lvs.sh /usr/local/bin/scl-lvs \
    && ln -sf /usr/local/bin/scl-pex.sh /usr/local/bin/scl-pex \
    && ln -sf /usr/local/bin/scl-openlane.sh /usr/local/bin/scl-openlane \
    && ln -sf /usr/local/bin/start-gui.sh /usr/local/bin/start-gui \
    && ln -sf /usr/local/bin/verify-toolchain.sh /usr/local/bin/verify-toolchain

# Configure Fluxbox desktop menu with EDA shortcuts
RUN mkdir -p /root/.fluxbox \
    && printf '[begin] (SCL Open-Source EDA)\n\
  [exec] (Terminal) {xterm -fa "DejaVu Sans Mono" -fs 11 -bg black -fg white}\n\
  [separator]\n\
  [exec] (KLayout) {bash -lc "source /usr/local/bin/scl-env.sh ${SCL_NODE:-cp8d} && klayout -e"}\n\
  [exec] (Xschem - 0.8um CP8D) {bash -lc "source /usr/local/bin/scl-env.sh cp8d && xschem"}\n\
  [exec] (Xschem - 1.2um C1D) {bash -lc "source /usr/local/bin/scl-env.sh c1d && xschem"}\n\
  [exec] (GTKWave) {gtkwave}\n\
  [exec] (OpenROAD GUI) {openroad -gui}\n\
  [separator]\n\
  [reconfig] (Reload Menu)\n\
[end]\n' > /root/.fluxbox/menu

# Configure Ngspice for HSPICE BSIM3v3.2 (Level 49) compatibility used by SCL PDKs
RUN printf 'set ngbehavior=hsa\nset ng_nomodcheck\n' > /root/.spiceinit

# Standard paths & environment
ENV PATH="/opt/eda/bin:/opt/OpenLane:/usr/local/bin:${PATH}"
ENV LD_LIBRARY_PATH="/opt/eda/lib:${LD_LIBRARY_PATH}"
ENV OPENLANE_ROOT="/opt/OpenLane"
ENV SCL_PDK_INSTALL_DIR="/opt/scl_pdks"
ENV SCL_NODE="cp8d"
ENV VNC_RESOLUTION="1600x960"
ENV NOVNC_PORT="6080"
ENV GUI="0"

# Create mount points & convenience symlinks matching SCL official manuals
RUN mkdir -p /pdks_zip /opt/scl_pdks /workspace \
    && ln -sfn /opt/OpenLane /root/OpenLane

# Auto-source SCL PDK environment for interactive bash shells
RUN printf '\n# SCL Open-Source EDA Environment\nif [ -d /opt/scl_pdks/open_pdks ]; then\n  source /usr/local/bin/scl-env.sh "${SCL_NODE:-cp8d}" --quiet\nfi\n' >> /root/.bashrc

WORKDIR /workspace
EXPOSE 6080 5901

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
