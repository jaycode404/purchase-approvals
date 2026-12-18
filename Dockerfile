# Production image. The compiled TypeScript is committed, so Node is not needed here.
FROM docker.io/library/ruby:3.4-slim AS base
WORKDIR /rails
ENV RAILS_ENV=production BUNDLE_DEPLOYMENT=1 BUNDLE_PATH=/usr/local/bundle BUNDLE_WITHOUT=development:test

FROM base AS build
RUN apt-get update -qq && apt-get install --no-install-recommends -y build-essential libyaml-dev pkg-config
COPY Gemfile Gemfile.lock ./
RUN bundle install && rm -rf "${BUNDLE_PATH}"/ruby/*/cache
COPY . .
RUN SECRET_KEY_BASE_DUMMY=1 ruby bin/rails assets:precompile

FROM base
RUN useradd rails --create-home --shell /bin/bash
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build --chown=rails:rails /rails /rails
USER rails
EXPOSE 3000
# db:prepare creates, migrates and seeds the demo database on first start.
CMD ["sh", "-c", "ruby bin/rails db:prepare && exec ruby bin/rails server -b 0.0.0.0 -p ${PORT:-3000}"]
