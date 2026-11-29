# ==============================================================================
# Precision Auto - Eureka Server Build (Root Dockerfile)
# ==============================================================================

# Stage 1: Build
FROM maven:3.9.9-eclipse-temurin-21-alpine AS builder
WORKDIR /app

COPY Backend/Backend/Eureka-Server/pom.xml .
COPY Backend/Backend/Eureka-Server/src ./src

RUN mvn clean package -DskipTests && \
    cp target/*.jar app.jar

# Stage 2: Runtime
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

RUN addgroup -S precision && adduser -S precision -G precision
USER precision:precision

COPY --from=builder /app/app.jar app.jar

EXPOSE 8761

ENTRYPOINT ["java", "-jar", "app.jar"]
