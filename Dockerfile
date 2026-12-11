### STAGE 1: Build ###
FROM node:20-alpine AS build-stage

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm install

COPY . .

RUN npx ng build --configuration=docker

### STAGE 2: Run ###
FROM nginx:alpine

# Remove default Nginx configuration and content
RUN rm -rf /etc/nginx/conf.d/default.conf && \
    rm -rf /usr/share/nginx/html/* && \
    mkdir -p /usr/share/nginx/html

# Copy Angular build output (handles both Universal SSR and standard builds)
COPY --from=build-stage /app/dist/dvdtheque-frontend-mat/browser/ /usr/share/nginx/html/
COPY --from=build-stage /app/dist/dvdtheque-frontend-mat/3rdpartylicenses.txt /usr/share/nginx/html/
COPY --from=build-stage /app/dist/dvdtheque-frontend-mat/prerendered-routes.json /usr/share/nginx/html/

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]