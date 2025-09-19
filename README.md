# dev-phone

A developer tool for testing SMS and Voice applications.

![A mock up of the dev phone UI](https://user-images.githubusercontent.com/8594375/167843260-ea78e367-8533-48e8-a90e-b287eb0ad588.gif)


This is a monorepo that contains two Dev Phone packages:

* the Dev Phone plugin, which uses the Twilio CLI to deploy Twilio account resources and launch a local development server to host the Dev Phone UI
* The Dev Phone UI, the user interface for the Dev Phone. It is a react app that is tightly coupled with the CLI plugin

## Use the Dev Phone

Local install (macOS/Homebrew)
- Install Twilio CLI via Homebrew:
  - brew tap twilio/brew && brew install twilio
- Install the Dev Phone plugin:
  - twilio plugins:install @twilio-labs/plugin-dev-phone
- Authenticate one of two ways:
  - twilio login (interactive OAuth), or
  - export TWILIO_ACCOUNT_SID=... and either:
    - export TWILIO_AUTH_TOKEN=...
    - or export TWILIO_API_KEY=SK... and export TWILIO_API_SECRET=...
- Launch:
  - twilio dev-phone


To use the Dev Phone, you'll need to first have [an up-to-date installation of the Twilio CLI](https://www.twilio.com/docs/twilio-cli/getting-started/install), as well as access to a spare Twilio phone number. That means that [you'll need an upgraded Twilio account](https://support.twilio.com/hc/en-us/articles/223183208-Upgrading-to-a-paid-Twilio-Account?_ga=2.24955578.160882329.1650457443-360531395.1625234680), not a trial account.

Once you've installed the Twilio CLI, you're ready to add the Dev Phone plugin with the following command:

`twilio plugins:install @twilio-labs/plugin-dev-phone`

Once it's installed, you can run the Dev Phone with the following command:

`twilio dev-phone`

Check out the [Dev Phone documentation](https://www.twilio.com/docs/labs/dev-phone) to learn more about installing and using the Dev Phone.

## Run with Docker

You can build and run the Dev Phone entirely via Docker. The image installs the Twilio CLI, builds the UI and plugin from this repository, and links the plugin into the CLI inside the container.

Prerequisites
- Docker
- (Optional) Make (for the provided Makefile targets)

Build the image
- Using Makefile (recommended):
  - make build IMAGE=dev-phone TAG=local
- Or using Docker directly:
  - docker build -t dev-phone:local .

Run the Dev Phone
- Provide Twilio credentials as environment variables and map the port (either Account SID + Auth Token, or Account SID + API Key/Secret):
  - TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx \
    TWILIO_AUTH_TOKEN=your_auth_token \
    make run
- Or with Docker directly:
  - docker run --rm \
      -p 1337:1337 \
      -e TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx \
      -e TWILIO_AUTH_TOKEN=your_auth_token \
      dev-phone:local
  - docker run --rm \
      -p 1337:1337 \
      -e TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx \
      -e TWILIO_API_KEY=SKxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx \
      -e TWILIO_API_SECRET=your_api_secret \
      dev-phone:local

Then open the UI at http://localhost:1337.

Advanced options
- TWILIO_DEV_PHONE_USER_TAG: scopes Twilio resources per user (e.g., export TWILIO_DEV_PHONE_USER_TAG=yourname). Cleanup operations in the CLI target only resources created with your user tag.
- TWILIO_DEV_PHONE_PORT: change the port exposed by the CLI (defaults to 1337). If set, also map the port when running the container.
- Passing a specific phone number:
  - docker run --rm -p 1337:1337 -e TWILIO_ACCOUNT_SID=... -e TWILIO_AUTH_TOKEN=... dev-phone:local twilio dev-phone --headless --phone-number +15551234567

Interactive use
- If you prefer to log in interactively instead of passing credentials:
  - make shell
  - Inside the container: twilio login
  - Then run: twilio dev-phone --headless

## Contribute to this plugin

Notes for folks working on this plugin are in [DEVELOPMENT.md](DEVELOPMENT.md).
