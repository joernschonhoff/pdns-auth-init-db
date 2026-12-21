FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS downloader
ARG PDNS_AUTH_VERSION

WORKDIR /src

RUN apk update \
    && apk add --no-cache wget \
    && wget "https://downloads.powerdns.com/releases/pdns-${PDNS_AUTH_VERSION}.tar.bz2" \
    && tar xf pdns-${PDNS_AUTH_VERSION}.tar.bz2

WORKDIR /src/pdns-${PDNS_AUTH_VERSION}

RUN mkdir /runtime \
    && find . -type f -name "schema.*.sql" -exec cp {} /runtime/ \;

FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS runtime

RUN apk update \
    && apk add --no-cache \
        mariadb-client \
        postgresql-client \
        sqlite

COPY --from=downloader /runtime/ /schemas/
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]
