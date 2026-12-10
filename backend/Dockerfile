FROM dart:stable AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN dart pub get

COPY . .
RUN dart pub global activate dart_frog_cli
ENV PATH="/root/.pub-cache/bin:${PATH}"
RUN dart_frog build
RUN dart build cli -t build/bin/server.dart -o /dist

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /dist/bundle/ /app/

EXPOSE 8080
CMD ["/app/bin/server"]
