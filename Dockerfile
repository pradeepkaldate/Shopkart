# Build Spring Boot WAR
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -q -DskipTests package

# WAR packaging keeps JSPs under webapp/; run with embedded Tomcat via java -jar
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app
COPY --from=build /build/target/*.war app.war
COPY uploads ./uploads
ENV PROJECT_PATH=/app
ENV SPRING_PROFILES_ACTIVE=docker
EXPOSE 8099
ENTRYPOINT ["java", "-jar", "app.war"]
