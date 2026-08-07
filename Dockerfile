FROM node:22.14.0-alpine AS frontend-build

WORKDIR /app/frontend/asis_unlp


RUN npm install -g npm@11.4.2

COPY frontend/asis_unlp/package.json frontend/asis_unlp/package-lock.json ./

RUN npm ci --legacy-peer-deps

COPY frontend/asis_unlp/ ./

RUN npx --package=@angular/cli@20.0.3 ng build --base-href /

FROM maven:3.9-eclipse-temurin-21 AS grupo5build

WORKDIR /home/app
COPY backend/pom.xml pom.xml
RUN mvn verify --fail-never

COPY backend/src ./src

COPY --from=frontend-build /app/frontend/asis_unlp/dist/asis_unlp/browser/ ./src/main/webapp/

RUN mvn package -DskipTests

FROM tomcat:11.0-jdk21-temurin-noble

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=grupo5build /home/app/target/app-web-1.0-SNAPSHOT.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]