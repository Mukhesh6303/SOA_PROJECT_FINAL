# ==============================================================================
# Precision Auto - Root Dockerfile for Frontend & Reverse Proxy
# ==============================================================================

# Stage 1: Build React application
FROM node:22-alpine AS build
WORKDIR /app

COPY frontend/package*.json ./
RUN npm install

COPY frontend/ .

ARG VITE_API_BASE_URL=""
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL

RUN npm run build

# Stage 2: Serve using Nginx
FROM nginx:alpine
WORKDIR /usr/share/nginx/html

RUN rm -rf ./*
COPY --from=build /app/dist .
COPY frontend/nginx.conf /etc/nginx/conf.d/default.conf
COPY frontend/nginx.conf.template /etc/nginx/templates/default.conf.template

ENV API_GATEWAY_HOST=api-gateway

EXPOSE 80

HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://localhost:80/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
