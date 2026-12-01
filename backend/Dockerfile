# ---------- Stage 1: build ----------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build

COPY pom.xml .
COPY src ./src

# Cache thư mục ~/.m2 giữa các lần build: lần sau chỉ tải phần còn thiếu,
# kể cả khi lần trước bị lỗi giữa chừng
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B package -DskipTests \
      -Daether.connector.http.retryHandler.count=5 \
      -Daether.connector.connectTimeout=60000 \
      -Daether.connector.requestTimeout=300000

# ---------- Stage 2: runtime ----------
FROM eclipse-temurin:21-jre-alpine AS runtime
WORKDIR /app

# Chạy bằng user thường thay vì root
RUN addgroup -S app && adduser -S app -G app
USER app

COPY --from=build /build/target/app.jar app.jar

EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s --start-period=40s --retries=5 \
  CMD wget -qO- http://127.0.0.1:8080/actuator/health >/dev/null || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
