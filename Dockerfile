FROM gradle:jdk17 AS build

# Keep in sync with keycloak-tv-extensions/build.gradle
ARG AMQP_CLIENT_VERSION=5.38.0

WORKDIR /home/app

COPY keycloak-tv-extensions/build.gradle keycloak-tv-extensions/settings.gradle ./
COPY keycloak-tv-extensions/gradle ./gradle
COPY keycloak-tv-extensions/src/main ./src/main

RUN gradle jar --no-daemon

RUN curl -fL -o /tmp/amqp-client.jar https://repo1.maven.org/maven2/com/rabbitmq/amqp-client/${AMQP_CLIENT_VERSION}/amqp-client-${AMQP_CLIENT_VERSION}.jar

# Keep in sync with keycloakVersion in keycloak-tv-extensions/build.gradle
FROM quay.io/keycloak/keycloak:26.8.2-3

COPY --from=build /home/app/build/libs/*.jar /opt/keycloak/providers/
COPY --from=build /tmp/amqp-client.jar /opt/keycloak/providers/amqp-client.jar

RUN /opt/keycloak/bin/kc.sh build --db=postgres --health-enabled=true --metrics-enabled=true --http-relative-path=/ --event-metrics-user-enabled=true --event-metrics-user-events=login,logout