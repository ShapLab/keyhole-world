# CI image: Node 26 with the backend's dependencies preinstalled in /opt/deps.
# scripts/ci-unit.sh links them in when package-lock.json matches.
FROM node:26-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends ripgrep && rm -rf /var/lib/apt/lists/*
WORKDIR /opt/deps
COPY package.json package-lock.json /opt/deps/
RUN npm ci --ignore-scripts --no-audit --no-fund && npm rebuild re2 bcrypt argon2 pkcs11js esbuild msgpackr-extract ssh2 cpu-features
