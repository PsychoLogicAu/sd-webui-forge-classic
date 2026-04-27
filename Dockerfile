# FROM nvidia/cuda:13.2.1-cudnn-devel-ubuntu24.04
FROM nvidia/cuda:13.0.3-cudnn-devel-ubuntu24.04

SHELL ["bash", "-lc"]

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=compute,utility,video

WORKDIR /workspace

RUN apt-get update && apt-get install -y --no-install-recommends \
        software-properties-common \
        dirmngr \
        gnupg \
        build-essential \
        ca-certificates \
        curl \
        git \
        ffmpeg \
        libglib2.0-0 \
        libsm6 \
        libxext6 \
        libxrender1 \
        libgl1 \
    && add-apt-repository -y ppa:deadsnakes/ppa \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        python3.13 \
        python3.13-venv \
        python3.13-dev \
    && rm -rf /var/lib/apt/lists/*

RUN python3.13 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.13 1
RUN python -m pip install --upgrade pip setuptools wheel

COPY requirements.txt ./
RUN pip install torch==2.11.0+cu130 torchvision==0.26.0+cu130 --index-url https://download.pytorch.org/whl/cu130
RUN pip install -r requirements.txt

COPY . .

EXPOSE 7860

CMD ["bash", "-lc", "python3 launch.py --listen --port 7860"]
