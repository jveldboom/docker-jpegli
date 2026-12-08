FROM alpine:3.25 AS builder

RUN apk --no-cache add \
    cmake \
    g++ \
    giflib-dev \
    git \
    lcms2-dev \
    libjpeg-turbo-dev \
    libpng-dev \
    linux-headers \
    pkgconf \
    samurai

# jpegli has no tagged releases, so pin an upstream commit
ARG JPEGLI_COMMIT="c7d342c25d3587ac0110c915989ad94f414b6c8d"

RUN git init /src && cd /src \
    && git remote add origin https://github.com/google/jpegli.git \
    && git fetch --depth 1 origin "${JPEGLI_COMMIT}" \
    && git checkout FETCH_HEAD \
    && git submodule update --init --depth 1 --recommend-shallow \
        third_party/highway third_party/libjpeg-turbo

RUN cmake -S /src -B /build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF \
        -DBUILD_TESTING=OFF \
        -DJPEGLI_VERSION="${JPEGLI_COMMIT}" \
        -DJPEGLI_ENABLE_BENCHMARK=OFF \
        -DJPEGLI_ENABLE_DOXYGEN=OFF \
        -DJPEGLI_ENABLE_JNI=OFF \
        -DJPEGLI_ENABLE_MANPAGES=OFF \
        -DJPEGLI_ENABLE_OPENEXR=OFF \
        -DJPEGLI_ENABLE_SJPEG=OFF \
        -DJPEGLI_ENABLE_TCMALLOC=OFF \
        -DJPEGLI_FORCE_SYSTEM_LCMS2=ON \
    && cmake --build /build --target cjpegli djpegli \
    && strip /build/tools/cjpegli /build/tools/djpegli

# collect license notices for jpegli and the code statically linked into it
RUN mkdir -p /licenses/jpegli /licenses/highway /licenses/libjpeg-turbo \
    && cp /src/LICENSE /src/PATENTS /licenses/jpegli/ \
    && cp /src/third_party/highway/LICENSE /licenses/highway/ \
    && cp /src/third_party/libjpeg-turbo/LICENSE.md /src/third_party/libjpeg-turbo/README.ijg /licenses/libjpeg-turbo/


FROM alpine:3.25

LABEL org.opencontainers.image.source=https://github.com/jveldboom/docker-jpegli
LABEL org.opencontainers.image.description="Google jpegli (cjpegli, djpegli) in Docker"
LABEL org.opencontainers.image.licenses=BSD-3-Clause

RUN apk --no-cache add \
    giflib \
    lcms2 \
    libgcc \
    libjpeg-turbo \
    libpng \
    libstdc++

COPY --from=builder /build/tools/cjpegli /build/tools/djpegli /usr/local/bin/
COPY --from=builder /licenses/ /usr/share/licenses/

WORKDIR /data

ENTRYPOINT ["cjpegli"]
