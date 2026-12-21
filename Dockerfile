# Dockerfile for rack-mini-profiler development
FROM ruby:3.2

# Install system dependencies needed for gem compilation
# mini_racer needs libv8, sassc needs compilation tools
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    curl \
    pkg-config \
    libv8-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Install bundler
RUN gem install bundler

# Copy dependency files first for better caching
# Note: lib/ is needed because gemspec requires mini_profiler/version
COPY Gemfile rack-mini-profiler.gemspec ./
COPY lib/ ./lib/
COPY website/Gemfile ./website/

# Install gems
RUN bundle install
RUN cd website && BUNDLE_GEMFILE=Gemfile bundle install

# Copy the rest of the application
COPY . .

# Generate vendor.js and asset version (needed for the gem to work)
RUN bundle exec rake update_asset_version

# Default command - can be overridden
CMD ["bash"]

