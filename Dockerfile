# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
#
# The application's production image: built on Ocean's build image, run
# on its distroless runtime image.
#
#   docker build -t my-app .
#   docker run --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges -p 8080:8080 my-app
#
# With a shell in the image (Debian slim):
#
#   docker build --build-arg OCEAN_RUNTIME=ghcr.io/letshark/ocean:0.1.1-slim -t my-app .
#
# OCEAN_VERSION must be the version of letshark/ocean in composer.lock:
# sea build refuses any other. Upgrade the two together (see README.md).
# A full version's tags never move; to pin the images' bytes as well, pass
# IMAGE:TAG@sha256:... as OCEAN_BUILD and OCEAN_RUNTIME.

ARG OCEAN_VERSION=0.1.1
ARG OCEAN_BUILD=ghcr.io/letshark/ocean:${OCEAN_VERSION}-build
ARG OCEAN_RUNTIME=ghcr.io/letshark/ocean:${OCEAN_VERSION}

FROM ${OCEAN_BUILD} AS build
# The dependencies first, so a change to src/ alone reuses this layer.
COPY composer.json composer.lock ./
RUN composer install --no-dev --classmap-authoritative --no-interaction --no-progress
COPY ocean.toml ./
COPY src ./src
# sea build checks the application and writes nothing unless it passes.
RUN composer dump-autoload --no-dev --classmap-authoritative && sea build

# Only what runs, owned by root and read-only to the runtime's user.
FROM ${OCEAN_RUNTIME}
COPY --from=build /app/vendor /app/vendor
COPY --from=build /app/src /app/src
COPY --from=build /app/build /app/build
# Ocean's images are labelled with Ocean's repository, version, revision
# and licence, and an image built on them inherits the labels. Fill these
# in with the application's own.
LABEL org.opencontainers.image.source="" \
      org.opencontainers.image.version="" \
      org.opencontainers.image.revision="" \
      org.opencontainers.image.licenses=""
