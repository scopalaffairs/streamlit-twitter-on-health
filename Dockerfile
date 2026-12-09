FROM python:3.11-slim
# shortcut: full apt upgrade from Debian security (openssl, zlib1g, libzstd) until the python base image ships them; drop the step then
# set --build-arg SECURITY_REFRESH=<date> on a redeploy: a changed value invalidates this layer, otherwise a cached copy keeps the old packages
ARG SECURITY_REFRESH=
RUN echo "security refresh: ${SECURITY_REFRESH}" \
 && apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir "pip>=26.2.2" && pip install --no-cache-dir -r requirements.txt

# Runtime braucht weder pip noch Build-Tools; deren mitgelieferte setuptools/wheel/jaraco.context-Versionen
# meldet der Scanner (CVE-Funde), obwohl der Dienst sie nicht nutzt. Wie in astrocarto entfernen.
RUN pip uninstall -y pip setuptools wheel
COPY . .
EXPOSE 8501
ENV PYTHONUNBUFFERED=1
CMD ["streamlit", "run", "twitter_on_health.py", "--server.port=8501", "--server.headless=true"]
