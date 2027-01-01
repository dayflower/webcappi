---
name: webcappi
description: Capture a web page as a PNG with the published Webcappi Docker image. Use for screenshots of URLs and local development sites, including responsive viewports, full-page captures, and pages that must wait for a CSS selector.
---

# Capture web pages with Webcappi

From the target project, invoke the bundled `scripts/capture.sh` by its absolute
path. Relative output paths resolve inside the target project. The script
requires Bash and access to a running Docker daemon.

```sh
bash /path/to/webcappi/scripts/capture.sh 'https://example.com/' mobile.png \
  -width=390 -height=844 '-ready-selector=main' -full-page
```

- Omit dimensions for a 1280 × 720 viewport. Use `-width=PX` and `-height=PX`
  for responsive layouts. `-full-page` captures the scrollable document at
  that viewport width.
- Use `-ready-selector=CSS` when the page signals readiness with an element.
  Quote selectors and URLs containing shell metacharacters.
- Use `-output-width=PX` or `-output-height=PX` to resize proportionally. Set
  both for a proportional resize and center crop to those dimensions.
- Choose a PNG path in an existing directory. Open the image if image inspection
  is available and return the saved path. The script replaces the destination
  only after a successful capture.

## Reach a local development server

- On Linux with a local Docker Engine, set `WEBCAPPI_NETWORK=host` for a server
  listening on host loopback and keep the `http://127.0.0.1:PORT` URL.
- On Docker Desktop, use `http://host.docker.internal:PORT` if the development
  server is reachable there.
- If the server is already in Docker, set `WEBCAPPI_NETWORK` to its existing
  network and use the service name and container port in the URL.

## Reuse an existing Webcappi setup

- Set `WEBCAPPI_IMAGE` to use another Webcappi image or tag. The default is
  `ghcr.io/dayflower/webcappi:0.2.0`.
- For a [prepared profile](https://github.com/dayflower/webcappi/blob/main/notes/PROFILES.md#configure-and-mount-a-bundle),
  set `WEBCAPPI_CONFIG` to a host JSON config and `WEBCAPPI_BUNDLES` to the
  bundle directory, referenced as `/bundles` in that config. Both are mounted
  read-only and must be readable by UID 10001. Select the profile with
  `-profile=NAME`.
- If Chromium reports a sandbox startup error, point to the
  [Webcappi host policy setup](https://github.com/dayflower/webcappi/blob/main/deploy/sandbox/README.md).
  For a host with policies already provisioned, set `WEBCAPPI_SECCOMP_PROFILE`
  to the seccomp JSON file and, where applicable, `WEBCAPPI_APPARMOR_PROFILE`
  to the loaded AppArmor profile name. Keep the browser sandbox enabled by
  default.
