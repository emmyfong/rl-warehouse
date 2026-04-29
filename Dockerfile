#PyTorch base with CUDA support
FROM pytorch/pytorch:2.2.1-cuda12.1-cudnn8-runtime

#environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=off

#system-level dependencies for Gymnasium and OpenGL
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    ffmpeg \
    libswscale-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN pip install poetry

# Copy only the dependency files first (this speeds up Docker rebuilds)
COPY pyproject.toml poetry.lock* /app/

# Install dependencies without creating a virtualenv (Docker is already isolated)
RUN poetry config virtualenvs.create false \
    && poetry install --no-interaction --no-ansi

# Copy the rest of the source code
COPY . /app

# The entrypoint can be overridden, but by default, it starts a bash shell
CMD ["/bin/bash"]