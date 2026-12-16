#!/bin/sh
set -eu

# PostgreSQL may still be starting when the container is first launched.
attempt=0
until bundle exec rails db:migrate; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 30 ]; then
    echo 'Database migration failed after 30 attempts' >&2
    exit 1
  fi
  sleep 2
done

exec bundle exec rails server -b 0.0.0.0 -p 3000
