# Simple Makefile to build and run the Dev Phone Docker image

# Image configuration
IMAGE ?= dev-phone
TAG ?= latest
FULL_IMAGE := $(IMAGE):$(TAG)
PLATFORM ?= linux/amd64
DOCKERFILE ?= Dockerfile
CONTEXT ?= .
# Optional build args (e.g., BUILD_ARGS="--build-arg NPM_TOKEN=...")
BUILD_ARGS ?=

.PHONY: build run shell

build:
	docker build --platform $(PLATFORM) -f $(DOCKERFILE) -t $(FULL_IMAGE) $(BUILD_ARGS) $(CONTEXT)

# Runs the container mapping the default port 1337 (can be overridden via env TWILIO_DEV_PHONE_PORT)
# Pass TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN as envs to authenticate the CLI.
run:
	docker run --rm \
	  -p $${TWILIO_DEV_PHONE_PORT:-1337}:$${TWILIO_DEV_PHONE_PORT:-1337} \
	  -e TWILIO_ACCOUNT_SID \
	  -e TWILIO_AUTH_TOKEN \
	  -e TWILIO_DEV_PHONE_USER_TAG \
	  -e TWILIO_DEV_PHONE_PORT \
	  -e TWILIO_API_KEY \
	  -e TWILIO_API_SECRET \
	  $(FULL_IMAGE)

# Open a shell in the image for interactive use (e.g., twilio login)
shell:
	docker run --rm -it $(FULL_IMAGE) bash
