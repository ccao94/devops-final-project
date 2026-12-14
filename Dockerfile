# build stage: Maven compiles the jar from app/
FROM maven:3.9.16-eclipse-temurin-17 AS build
WORKDIR /build
# copy the pom first, so the dependencies layer stays in cache when only the code changes
COPY app/pom.xml .
RUN mvn -B -q dependency:go-offline
COPY app/src ./src
# tests already run in the CI test job
RUN mvn -B -q package -DskipTests

# run stage: only a small JRE, no Maven and no JDK
FROM eclipse-temurin:17.0.21.1_2-jre-alpine
# same uid as runAsUser in k8s/base/deployment.yaml
RUN addgroup -S -g 10001 app && adduser -S -u 10001 -G app app
WORKDIR /app
COPY --from=build --chown=app:app /build/target/notes-0.0.1.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]