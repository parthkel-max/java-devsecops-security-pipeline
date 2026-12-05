FROM eclipse-temurin:21-jdk-alpine

# Patch HIGH-severity OpenSSL & BusyBox CVEs detected by Trivy
RUN apk update && apk upgrade --no-cache

# Security Best Practice: Create a non-root user and group
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app
COPY src/Main.java /app/src/Main.java

# Compile the Java microservice
RUN mkdir -p /app/out && javac -d /app/out /app/src/Main.java

# Drop root privileges before running the application
USER appuser

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://localhost:8080/health || exit 1

CMD ["java", "-cp", "/app/out", "com.parth.devsecops.Main"]
