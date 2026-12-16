FROM node:20-bookworm-slim AS frontend
WORKDIR /app/react_ui
COPY react_ui/package*.json ./
RUN npm ci
COPY react_ui/ ./
RUN npm run build

FROM ruby:3.1.6-slim-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends build-essential libpq-dev && rm -rf /var/lib/apt/lists/*
WORKDIR /app
ENV RAILS_ENV=production BUNDLE_WITHOUT=development:test RAILS_SERVE_STATIC_FILES=1 RAILS_LOG_TO_STDOUT=1
COPY rails_api/Gemfile rails_api/Gemfile.lock ./
RUN bundle install
COPY rails_api/ ./
COPY --from=frontend /app/react_ui/build/ ./public/
COPY docker-entrypoint.sh /usr/local/bin/app-entrypoint
RUN chmod +x /usr/local/bin/app-entrypoint && useradd --create-home app && chown -R app:app /app
USER app
EXPOSE 3000
ENTRYPOINT ["app-entrypoint"]
