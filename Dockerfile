ARG APP_NAME=learning-docker

# ---------- Stage 1: build ----------
FROM node:22-alpine AS build
WORKDIR /app

# Copy package files trước để tận dụng cache layer cài thư viện
COPY package*.json ./
RUN npm ci --fetch-retries=5 --fetch-retry-mintimeout=20000 --fetch-timeout=300000

COPY . .
RUN npm run build -- --configuration=production

# ---------- Stage 2: runtime ----------
FROM nginx:alpine-slim AS runtime
ARG APP_NAME

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/${APP_NAME}/browser /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1/ >/dev/null || exit 1

CMD ["nginx", "-g", "daemon off;"]