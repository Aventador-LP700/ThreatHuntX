FROM node:26.13.1-alpine@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5 AS build
WORKDIR /opt/web
COPY frontend/package.json frontend/package-lock.json ./
RUN --mount=type=secret,id=threathuntx_build_ca,mode=0444 \
    if [ -s /run/secrets/threathuntx_build_ca ]; then \
        export NODE_EXTRA_CA_CERTS=/run/secrets/threathuntx_build_ca; \
    fi \
    && npm ci --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

FROM nginx:1.30.5-alpine@sha256:0985e772fb9f729e6fa0980da05fca5d9c468e870eed43071545afa9d2e27d94
COPY --chown=101:101 infra/docker/nginx.conf /etc/nginx/nginx.conf
COPY --from=build --chown=101:101 /opt/web/dist /usr/share/nginx/html
COPY --chown=101:101 LICENSE THIRD_PARTY_NOTICES.md docs/licenses/*.txt /usr/share/nginx/html/licenses/
USER 101:101
EXPOSE 8080
ENTRYPOINT ["nginx", "-g", "daemon off;"]
