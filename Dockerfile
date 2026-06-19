# syntax=docker/dockerfile:1

# --- Build stage: compile the Vite SPA -------------------------------------
FROM node:20-alpine AS build
WORKDIR /app

# VITE_API_URL is baked in at build time (import.meta.env). The browser runs on
# the host, so it must reach the backend via the host-published port.
ARG VITE_API_URL=http://localhost:3000
ENV VITE_API_URL=$VITE_API_URL

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# --- Runtime stage: serve the static build with nginx ----------------------
FROM nginx:1.27-alpine AS runtime
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
