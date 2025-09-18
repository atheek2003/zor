# syntax=docker/dockerfile:1.4
FROM python:3.11-alpine AS builder

WORKDIR /app

# Install system dependencies
RUN apk add --no-cache --virtual .build-deps \
    build-base python3-dev libffi-dev musl-dev

# Copy only the dependency definition files
COPY pyproject.toml ./
COPY requirements.txt ./

# Create and activate a virtual environment
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip setuptools wheel
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application source code
COPY . .

# Expose the application port (if applicable)
# EXPOSE 8000

# Set the entrypoint for the application

# Security: Run as non-root user
RUN addgroup -g 1001 -S appuser && adduser -S appuser -G appuser
USER appuser
CMD ["python", "main.py"]

# Health check (example - adjust as needed)
HEALTHCHECK --interval=30s --timeout=10s --retries=3 CMD python -c "import socket; s = socket.socket(socket.AF_INET, socket.SOCK_STREAM); s.connect(('127.0.0.1', 8000)); s.close()" || exit 1

# Metadata labels
LABEL org.opencontainers.image.title="zor"
LABEL org.opencontainers.image.description="Python application"
LABEL org.opencontainers.image.version="1.0"
LABEL org.opencontainers.image.source="https://github.com/example/zor"
LABEL org.opencontainers.image.created=$BUILD_DATE

# Define environment variables (if needed)
# ENV APP_SETTINGS=config.DevelopmentConfig