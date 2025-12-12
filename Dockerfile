FROM ubuntu:24.04

# Set environment variables to avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

# Install system dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    build-essential \
    cmake \
    libssl-dev \
    libffi-dev \
    python3-dev \
    python3-pip \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install miniconda
RUN wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh && \
    bash miniconda.sh -b -p /opt/miniconda && \
    rm miniconda.sh

ENV PATH="/opt/miniconda/bin:$PATH"

# Initialize conda
RUN conda init bash && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r && \
    conda config --system --prepend channels conda-forge && \
    conda config --system --set auto_update_conda false

# Create conda environment with Python 3.9 and CMake 3.14
RUN conda create -n habitat python=3.9 cmake=3.14.0 -y

# Activate habitat env and install habitat-sim with bullet physics
SHELL ["/bin/bash", "-c"]
RUN source activate habitat && \
    conda install -c conda-forge -c aihabitat habitat-sim withbullet -y

# Clone and install habitat-lab stable version
RUN git clone --branch stable https://github.com/facebookresearch/habitat-lab.git /opt/habitat-lab && \
    cd /opt/habitat-lab && \
    source activate habitat && \
    pip install -e habitat-lab

# Install habitat-baselines with additional requirements
RUN cd /opt/habitat-lab && \
    source activate habitat && \
    pip install -e habitat-baselines

# Set working directory
WORKDIR /opt/habitat-lab

# Setup GPU access - configure nvidia-docker
ENV NVIDIA_VISIBLE_DEVICES=all
ENV NVIDIA_DRIVER_CAPABILITIES=compute,utility

# Default command
CMD ["/bin/bash"]
