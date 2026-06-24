# --- Etapa 1: Construcción (Build) ---
FROM node:18-alpine AS builder
WORKDIR /app

# Copiar dependencias e instalar
COPY package*.json ./
RUN npm ci

# Copiar el código fuente y compilar para producción
COPY . .
RUN npm run build -- --configuration production

# --- Etapa 2: Producción (Nginx no root) ---
# Usa la imagen oficial sin privilegios de root exigida
FROM nginxinc/nginx-unprivileged:alpine

# Copia los archivos compilados de Angular desde la Etapa 1
# Nota: Verifica que la ruta 'dist/casino-frontend/browser' coincida con la salida de tu angular.json
COPY --from=builder /app/dist/casino-frontend/browser /usr/share/nginx/html

# Exponer el puerto interno solicitado
EXPOSE 8080

# Arrancar nginx
CMD ["nginx", "-g", "daemon off;"]
