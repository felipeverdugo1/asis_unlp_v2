# ETAPA 1: Frontend (Angular 20)
FROM node:22.14.0-alpine AS frontend-build

WORKDIR /app/frontend/asis_unlp

# Pineamos npm
RUN npm install -g npm@11.4.2

# Copiamos explícitamente ambos archivos requeridos por npm ci
COPY frontend/asis_unlp/package.json frontend/asis_unlp/package-lock.json ./

# Instalación estricta y limpia basada en package-lock.json
RUN npm ci --legacy-peer-deps

# Copiamos el resto del código del frontend
COPY frontend/asis_unlp/ ./

# Compilamos la app en Angular 20
RUN npx --package=@angular/cli@20.0.3 ng build --base-href /

# ETAPA 2: Construcción del Backend (Java 21 + Maven)
FROM maven:3.9-eclipse-temurin-21 AS grupo5build

WORKDIR /home/app
COPY backend/pom.xml pom.xml
RUN mvn verify --fail-never

COPY backend/src ./src

# Incluye la subcarpeta asis_unlp
COPY --from=frontend-build /app/frontend/asis_unlp/dist/asis_unlp/browser/ ./src/main/webapp/

RUN mvn package -DskipTests

# ETAPA 3: Servidor de aplicación (Tomcat 11 en Java 21)
FROM tomcat:11.0-jdk21-temurin-noble

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=grupo5build /home/app/target/app-web-1.0-SNAPSHOT.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]