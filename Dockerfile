# Stage 1: Build the ShopCalc JAR with Maven and JDK 17
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /src
COPY pom.xml .
COPY src ./src
RUN mvn -B package -DskipTests

# Stage 2: Run the JAR on a lightweight Java 17 runtime
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /src/target/shopcalc.jar /app/shopcalc.jar

# Default RegNo (can be overridden at docker run time with -e REG_NO=...)
ENV REG_NO=FA23-BSE-041

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shopcalc.jar"]
