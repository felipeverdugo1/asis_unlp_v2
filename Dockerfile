# ETAPA 1: Construcción del Frontend (Angular)
FROM node:22 AS frontend-build

WORKDIR /app
COPY frontend/asis_unlp ./frontend/
WORKDIR /app/frontend
RUN npm install
RUN npx ng build --base-href /

# ETAPA 2: Construcción del Backend (Java 21 + Maven)
FROM maven:3.9-eclipse-temurin-21 AS grupo5build

WORKDIR /home/app
COPY backend/pom.xml pom.xml
RUN mvn verify --fail-never

COPY backend/src ./src

# Copia el frontend compilado dentro de la estructura del backend
COPY --from=frontend-build /app/frontend/dist/asis_unlp/browser/ ./src/main/webapp/

RUN mvn package -DskipTests

# ETAPA 3: Servidor de aplicación (Tomcat 11 en Java 21)
FROM tomcat:11.0-jdk21-temurin-noble

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=grupo5build /home/app/target/app-web-1.0-SNAPSHOT.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
