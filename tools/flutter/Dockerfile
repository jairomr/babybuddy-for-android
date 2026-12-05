FROM ghcr.io/cirruslabs/flutter:3.38.3@sha256:b10fec76b58630251a97b25ce7b59c01297c11afd526a276d4304c597e36db93
ENV CI=true FLUTTER_SUPPRESS_ANALYTICS=true
RUN apt-get update && apt-get install -y --no-install-recommends clang-18=1:18.1.3-1ubuntu1 lld-18=1:18.1.3-1ubuntu1 llvm-18=1:18.1.3-1ubuntu1 \
    && ln -s /usr/bin/clang-18 /usr/local/bin/clang \
    && ln -s /usr/bin/clang++-18 /usr/local/bin/clang++ \
    && rm -rf /var/lib/apt/lists/*
RUN flutter config --no-analytics
WORKDIR /workspace
