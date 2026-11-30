FROM maven:3.9-eclipse-temurin-21 AS builder
WORKDIR /app
COPY pom.xml .
COPY apps apps
RUN mvn clean package -pl apps/travel-card-service -am -DskipTests

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
ARG DD_TRACE_VERSION=1.69.1
COPY --from=builder /app/apps/travel-card-service/target/*.jar app.jar
RUN wget -q -O /app/dd-java-agent.jar https://github.com/DataDog/dd-trace-java/releases/download/v${DD_TRACE_VERSION}/dd-java-agent-${DD_TRACE_VERSION}.jar
EXPOSE 8082
ENTRYPOINT ["java", "-javaagent:/app/dd-java-agent.jar", "-jar", "app.jar"]