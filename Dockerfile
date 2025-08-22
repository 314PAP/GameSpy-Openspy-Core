FROM debian:stable-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential g++ make git pkg-config \
    default-libmysqlclient-dev libgeoip-dev libssl-dev zlib1g-dev \
    liblua5.4-dev ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN mkdir -p openspy/modules && make start

FROM debian:stable-slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    libmysqlclient-dev libgeoip1 libssl3 zlib1g liblua5.4-0 mariadb-client bash && rm -rf /var/lib/apt/lists/*
WORKDIR /srv/openspy
COPY --from=build /app/openspy/openspy ./openspy
COPY --from=build /app/openspy/modules ./openspy/modules
COPY openspy.cfg ./openspy.cfg
COPY GameTracker.sql Gamemaster.sql Presence.sql ./
COPY scripts/init_db.sh ./scripts/init_db.sh
RUN chmod +x ./scripts/init_db.sh
ENV MYSQL_HOST=db \
    MYSQL_ROOT_PASSWORD=secret
EXPOSE 6667 28910 27900 29900 29901 27901
ENTRYPOINT ["./openspy"]
