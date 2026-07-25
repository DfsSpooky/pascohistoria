# --- Stage 1: Build Flutter Web ---
FROM ghcr.io/cirrusci/flutter:3.24.0 AS build

WORKDIR /app

# Accept API_URL as build argument for Flutter
ARG API_URL=http://127.0.0.1:8000/api
ENV API_URL=${API_URL}

# Copy dependency files and fetch packages
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Copy all source files
COPY . .

# Build Flutter Web in release mode passing API_URL environment variable
RUN flutter build web --release --dart-define=API_URL=${API_URL}

# --- Stage 2: Serve Flutter Web with Nginx ---
FROM nginx:alpine

# Remove default nginx website
RUN rm -rf /usr/share/nginx/html/*

# Copy compiled Flutter web assets from build stage
COPY --from=build /app/build/web /usr/share/nginx/html

# Copy custom Nginx configuration for SPA routing
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
