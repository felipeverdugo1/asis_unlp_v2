# Proyecto 

Aplicación web completa (Angular + Java/Jersey + MySQL) integrada y desplegada mediante Docker y Docker Compose.

---

## 🛠️ Arquitectura

La aplicación utiliza **Docker Multi-Stage Build** para empaquetar todo en una única imagen:

1. **Frontend (Node 22):** Compila Angular.
2. **Backend (Maven / Java 21):** Inyecta el frontend compilado y genera el paquete `.war`.
3. **Servidor (Tomcat 11):** Despliega el `.war` con el Frontend y la API REST en el puerto `8080`.
4. **Base de Datos:** MySQL 8.0 en un contenedor independiente en el puerto `3306`.

---

## 🚀 Despliegue Rápido

### 1. Iniciar los servicios
Desde la raíz del repositorio, ejecuta:

```bash
docker compose -f docker-compose/docker-compose.yml up --build -d