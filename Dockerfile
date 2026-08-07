# ETAPA 1: Frontend (Angular 20)
FROM node:22.14.0-alpine AS frontend-build

WORKDIR /app/frontend/asis_unlp

# Pineamos npm
RUN npm install -g npm@11.4.2

# Copiamos primero package.json para aprovechar el caché
COPY frontend/asis_unlp/package*.json ./
RUN npm ci --legacy-peer-deps

# Copiamos el resto del código del frontend
COPY frontend/asis_unlp/ ./

# Compilamos Angular
RUN npx --package=@angular/cli@20.0.3 ng build --base-href /

# ----------------------------------------------------------------

# ETAPA 2: Backend (Maven)
FROM maven:3.9-eclipse-temurin-21 AS grupo5build

WORKDIR /home/app

COPY backend/pom.xml pom.xml
RUN mvn verify --fail-never
COPY backend/src ./src

# COPIA DEL FRONTEND: Se apunta a la ruta donde la Etapa 1 colocó el WORKDIR + dist
# (Ajusta quitando /browser si tu build no genera esa subcarpeta)
COPY --from=frontend-build /app/frontend/asis_unlp/dist/asis_unlp/browser/ ./src/main/webapp/

RUN mvn package -DskipTests