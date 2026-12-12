FROM ubuntu:22.04
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash build-essential autoconf automake libtool gettext pkg-config \
    ca-certificates curl wget git file binutils patchelf xz-utils bzip2 \
    python3 libc6-i386 lib32stdc++6 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /workspace
ENV BUILD_TOOLCHAIN=/opt/drobo-toolchain
ENTRYPOINT ["/bin/bash", "./build.sh"]
CMD ["check"]
