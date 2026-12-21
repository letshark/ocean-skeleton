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
#   docker build --build-arg OCEAN_RUNTIME=registry.letshark.com/ocean:0.1-slim -t my-app .
#
# Pin the two images by digest once you deploy (IMAGE:TAG@sha256:...), so
# a rebuilt tag cannot change your build.

ARG OCEAN_BUILD=registry.letshark.com/ocean:0.1-build
ARG OCEAN_RUNTIME=registry.letshark.com/ocean:0.1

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
