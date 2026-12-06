FROM node:20-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
# CRA inlines these into the static bundle at build time (not read at
# container runtime) — .env is gitignored (it holds real secrets), so
# these must come in as build args instead, sourced from the server's
# own .env next to docker-compose.yml.
ARG REACT_APP_API_URL
ARG REACT_APP_API_SECRET_KEY
ARG REACT_APP_API_SECRET
ARG REACT_APP_RECAPTCHA_SITE_KEY
ENV REACT_APP_API_URL=$REACT_APP_API_URL \
    REACT_APP_API_SECRET_KEY=$REACT_APP_API_SECRET_KEY \
    REACT_APP_API_SECRET=$REACT_APP_API_SECRET \
    REACT_APP_RECAPTCHA_SITE_KEY=$REACT_APP_RECAPTCHA_SITE_KEY
RUN npm run build

FROM nginx:alpine
COPY --from=build /app/build /usr/share/nginx/html
COPY ./spa.conf /etc/nginx/conf.d/default.conf
