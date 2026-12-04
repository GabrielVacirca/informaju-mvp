# Estágio 1: Build do Monólito Spring Boot
FROM eclipse-temurin:21-jdk-alpine AS builder
WORKDIR /workspace

COPY pom.xml mvnw ./
COPY .mvn .mvn

RUN sed -i 's/\r$//' mvnw .mvn/wrapper/maven-wrapper.properties \
    && chmod +x mvnw \
    && ./mvnw dependency:go-offline -B

COPY src src
RUN ./mvnw clean package -DskipTests -B

# Estágio 2: Imagem de execução enxuta e segura
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

RUN addgroup -S informaju && adduser -S informaju -G informaju

COPY --from=builder /workspace/target/*.jar app.jar

RUN chown -R informaju:informaju /app
USER informaju

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=5 \
  CMD wget -qO- http://localhost:8080/actuator/health | grep -q "UP" || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
