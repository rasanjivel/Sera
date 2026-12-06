# Official Dart image: https://hub.docker.com/_/dart
FROM dart:stable AS build

WORKDIR /app





# Copy dependencies
COPY pubspec.* ./
COPY pubspec_overrides.yaml* ./
RUN dart pub get

# Copy app source
COPY . .

# Ensure packages are still up-to-date if anything has changed
RUN dart pub get --offline

# AOT compile
RUN dart build cli -t bin/server.dart -o /dist

# Build minimal serving image from AOT-compiled `/dist` and required system
# libraries and configuration files stored in `/runtime/` from the build stage
FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /dist/bundle/ /app/


# Start server.
CMD ["/app/bin/server"]
