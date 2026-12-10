FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS downloader
ARG PDNS_AUTH_VERSION

WORKDIR /src

RUN apk update \
    && apk add --no-cache wget \
    && wget "https://downloads.powerdns.com/releases/pdns-${PDNS_AUTH_VERSION}.tar.bz2" \
    && tar xf pdns-${PDNS_AUTH_VERSION}.tar.bz2

WORKDIR /src/pdns-${PDNS_AUTH_VERSION}

RUN mkdir /runtime \
    && find . -type f -name "schema.*.sql" -exec cp {} /runtime/ \;

FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS runtime

RUN apk update \
    && apk add --no-cache \
        mariadb-client \
        postgresql-client \
        sqlite

COPY --from=downloader /runtime/ /schemas/
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]
