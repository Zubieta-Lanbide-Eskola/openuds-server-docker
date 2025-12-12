FROM python:3.14.0-slim AS builder

# Set environment variables to optimize Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1 

RUN apt update&&apt install -y \
    build-essential   \
    libcurl4-gnutls-dev \
    default-libmysqlclient-dev     \
    libgnutls28-dev \
    libldap2-dev \
    libsasl2-dev     \
    libxslt1-dev \
    libxml2-dev \
    libffi-dev \
    libgtk-3-0     \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libmemcached-dev \
    libmariadb-dev \
    tzdata \
    libxmlsec1-dev     \
    pkg-config  
    

ENV TZ=Europe/Madrid
COPY server/src /app
COPY server/requirements.txt /app
WORKDIR /app/

RUN pip3 install --no-cache-dir -r requirements.txt
# Stage 2: Production stage
FROM python:3.14.0-slim

RUN apt update&&apt install -y \
    libgtk-3-0     \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libmariadb3 \
    tzdata  \
    pkg-config  
    
RUN useradd -m -r appuser && \
   mkdir -p /app/log && \
   chown -R appuser /app
 
# Copy the Python dependencies from the builder stage
COPY --from=builder /usr/local/lib/python3.14/site-packages/ /usr/local/lib/python3.14/site-packages/
COPY --from=builder /usr/local/bin/ /usr/local/bin/

ENV TZ=Europe/Madrid
COPY --chown=appuser:appuser server/src /app


WORKDIR /app/
#RUN pip3 install --no-cache-dir -r requirements.txt
#RUN pip3 install --no-cache-dir gunicorn
COPY --chmod=755 <<EOT ./entrypoint.sh
#!/usr/bin/env bash
set -e
gunicorn --preload -b:8000 --env DJANGO_SETTINGS_MODULE=server.settings server.wsgi
EOT
CMD ["./entrypoint.sh"]
