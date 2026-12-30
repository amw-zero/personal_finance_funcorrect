FROM docker.io/library/node:22-trixie-slim AS frontend
WORKDIR /build
COPY react_ui/package*.json ./
RUN npm ci --no-audit --no-fund
COPY react_ui/ ./
RUN npm run build

FROM docker.io/library/ruby:3.4.13-slim-trixie
ARG PG_MAJOR=17
ENV PG_MAJOR=$PG_MAJOR \
    BUNDLE_WITHOUT=development:test \
    BUNDLE_FROZEN=true \
    RAILS_ENV=production \
    RAILS_LOG_TO_STDOUT=1 \
    RAILS_SERVE_STATIC_FILES=1 \
    DATABASE_URL=postgresql:///personal_finance?host=/run/postgresql \
    PORT=3000
RUN groupadd --gid 1000 postgres \
    && useradd --uid 1000 --gid 1000 --home-dir /var/lib/postgresql postgres \
    && groupadd --gid 1001 finance \
    && useradd --uid 1001 --gid 1001 --home-dir /app finance \
    && apt-get update \
    && apt-get install --no-install-recommends -y build-essential libpq-dev gosu postgresql-$PG_MAJOR \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY rails_api/Gemfile rails_api/Gemfile.lock ./
RUN bundle install
COPY rails_api/ ./
COPY --from=frontend /build/build/ /app/public/
COPY deploy/start-production /usr/local/bin/start-production
RUN mv /app/public/index.html /app/frontend.html \
    && install -d -o finance -g finance /app/tmp /app/tmp/pids /app/log \
    && usermod --home /app/tmp finance
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/start-production"]
