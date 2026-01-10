# Ada/SPARK Development Container for ARM Embedded Development
FROM ubuntu:22.04

# Avoid prompts from apt
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Install basic dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    build-essential \
    python3 \
    python3-pip \
    make \
    gdb-multiarch \
    openocd \
    dfu-util \
    stlink-tools \
    usbutils \
    nano \
    vim \
    ca-certificates \
    gnupg \
    lsb-release \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && apt-get update \
    && apt-get install -y sudo \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME \
    && rm -rf /var/lib/apt/lists/*

# Install GNAT Community 2021 ARM ELF toolchain
# Note: You may need to update this URL or use a different method to obtain GNAT
WORKDIR /tmp

# Alternative: Install gcc-arm-none-eabi as fallback
RUN apt-get update && apt-get install -y \
    gcc-arm-none-eabi \
    libnewlib-arm-none-eabi \
    && rm -rf /var/lib/apt/lists/*

# For GNAT Community, users can manually install it or mount from host
# The recommended approach is to download GNAT Community 2021 ARM ELF from:
# https://www.adacore.com/download
# And either:
# 1. Install it in the Dockerfile (if you have redistribution rights)
# 2. Mount it from the host system
# 3. Create a volume with the toolchain

# Create directories for toolchain installation
RUN mkdir -p /opt/GNAT/2021 && \
    chown -R $USERNAME:$USERNAME /opt/GNAT

# Set up environment
ENV PATH="/opt/GNAT/2021/bin:${PATH}"
ENV GPR_PROJECT_PATH="/opt/GNAT/2021/lib/gnat"

# Install arm-eabi-gdb for debugging (if available)
# Note: This might need to be built from source or obtained from GNAT Community

# Set working directory
WORKDIR /workspace

# Switch to non-root user
USER $USERNAME

# Set up shell prompt
RUN echo 'export PS1="\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ "' >> ~/.bashrc

# Display instructions on how to complete the setup
RUN echo "echo ''" >> ~/.bashrc && \
    echo "echo '==========================================='" >> ~/.bashrc && \
    echo "echo 'Ada/SPARK ARM Development Container'" >> ~/.bashrc && \
    echo "echo '==========================================='" >> ~/.bashrc && \
    echo "echo 'NOTE: This container uses gcc-arm-none-eabi'" >> ~/.bashrc && \
    echo "echo ''" >> ~/.bashrc && \
    echo "echo 'For full GNAT Ada support, you need to:'" >> ~/.bashrc && \
    echo "echo '1. Download GNAT Community 2021 ARM ELF from AdaCore'" >> ~/.bashrc && \
    echo "echo '2. Install it to /opt/GNAT/2021 or mount from host'" >> ~/.bashrc && \
    echo "echo ''" >> ~/.bashrc && \
    echo "echo 'Available tools:'" >> ~/.bashrc && \
    echo "echo '  - arm-none-eabi-gcc (installed)'" >> ~/.bashrc && \
    echo "echo '  - openocd (installed)'" >> ~/.bashrc && \
    echo "echo '  - dfu-util (installed)'" >> ~/.bashrc && \
    echo "echo '  - st-flash (installed)'" >> ~/.bashrc && \
    echo "echo '==========================================='" >> ~/.bashrc && \
    echo "echo ''" >> ~/.bashrc

CMD ["/bin/bash"]
