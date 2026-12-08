# Build stage: resolve and install dependencies into a virtualenv
FROM python:3.14-slim AS builder

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && pip uninstall -y pip

# Runtime stage: carry over only the venv and the app
FROM python:3.14-slim

# Apply Debian security updates so Trivy sees a patched base image
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Drop the base image's pip bundle (pip plus its vendored msgpack, urllib3,
# setuptools): nothing installs packages at runtime and it is a CVE surface.
RUN rm -rf /usr/local/lib/python3.14/site-packages/pip* \
           /usr/local/lib/python3.14/site-packages/_distutils_hack \
           /usr/local/lib/python3.14/site-packages/pkg_resources \
           /usr/local/bin/pip*

WORKDIR /app
COPY app.py .

RUN useradd --create-home appuser
USER appuser

EXPOSE 5000
CMD ["python", "app.py"]
