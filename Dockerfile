# Dev Phone Dockerfile
# - Installs Twilio CLI via apt and npm (as per docs)
# - Builds the monorepo packages (UI + Plugin)
# - Links the plugin from this repository into the Twilio CLI
# - Defaults to launching the Dev Phone headlessly

FROM node:20-bookworm-slim

# Install prerequisites and Twilio CLI via apt
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        wget \
        gnupg \
        apt-transport-https \
        ca-certificates \
        git \
    && rm -rf /var/lib/apt/lists/*

# Twilio apt repo and CLI package
RUN wget -qO- https://twilio-cli-prod.s3.amazonaws.com/twilio_pub.asc | apt-key add - \
    && echo 'deb https://twilio-cli-prod.s3.amazonaws.com/apt/ /' > /etc/apt/sources.list.d/twilio.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends twilio \
    && rm -rf /var/lib/apt/lists/*

# Also install the npm-provided CLI (per docs)
RUN npm install -g twilio-cli@latest

# Prepare app workspace
WORKDIR /app

# Leverage Docker layer caching by copying manifests first
COPY package*.json ./
COPY turbo.json ./
COPY packages/dev-phone-ui/package*.json packages/dev-phone-ui/
COPY packages/plugin-dev-phone/package*.json packages/plugin-dev-phone/

# Install workspaces (dev deps included for build)
RUN npm i --workspaces

# Now copy full source
COPY . .

# Build UI and Plugin
RUN npm run build --workspace=packages/dev-phone-ui \
    && npm run build --workspace=packages/plugin-dev-phone

# Link the plugin from this repository into the Twilio CLI
RUN twilio plugins:link /app/packages/plugin-dev-phone

# Default port and optional user tag for user-scoped resources
ENV TWILIO_DEV_PHONE_PORT=1337
# ENV TWILIO_DEV_PHONE_USER_TAG=yourname

# Expose the default port (actual port can be overridden by env)
EXPOSE 1337

# By default, run the Dev Phone headlessly.
# Provide TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN at runtime, or use `twilio login` in an interactive container.
CMD ["twilio", "dev-phone", "--headless"]
