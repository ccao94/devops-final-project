# build stage: Maven compiles the jar from app/
FROM --platform=$BUILDPLATFORM maven:3.9.16-eclipse-temurin-17 AS build
WORKDIR /build
# copy the pom first, so the dependencies layer stays in cache when only the code changes
COPY app/pom.xml .
RUN mvn -B -q dependency:go-offline
COPY app/src ./src
# tests already run in the CI test job
RUN mvn -B -q package -DskipTests

# run stage: only the JRE, no Maven and no JDK
# noble (Ubuntu) instead of alpine: the alpine tag has no arm64 image, so it did not run on Mac
FROM eclipse-temurin:17.0.21.1_2-jre-noble
# same uid as runAsUser in k8s/base/deployment.yaml
RUN groupadd --system --gid 10001 app && useradd --system --uid 10001 --gid app --no-create-home app
WORKDIR /app
COPY --from=build --chown=app:app /build/target/notes-0.0.1.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]