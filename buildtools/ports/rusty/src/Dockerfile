FROM rhh-base

RUN apt-get update && apt-get install -y --no-install-recommends python3 \
 && rm -rf /var/lib/apt/lists/*

# Rusty's windowed runtime uses SDL3. Install upstream SDL3 headers/CMake
# metadata for linking, but ship the PortMaster SDL3-to-SDL2 shim at runtime.
ARG SDL3_TAG=release-3.2.30
RUN git clone --depth 1 --branch "$SDL3_TAG" https://github.com/libsdl-org/SDL.git /tmp/SDL3 \
 && cmake -S /tmp/SDL3 -B /tmp/SDL3/build -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF \
        -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF \
        -DSDL_UNIX_CONSOLE_BUILD=ON \
        -DSDL_ALSA=OFF -DSDL_PULSEAUDIO=OFF \
 && cmake --build /tmp/SDL3/build --parallel \
 && cmake --install /tmp/SDL3/build \
 && rm -rf /tmp/SDL3

ARG SDL3_SHIM_COMMIT=6057d79baf8321bf190479a699655f06cc2a962f
RUN git clone --branch sdl2-backend https://github.com/bmdhacks/SDL.git /tmp/sdl3-shim \
 && cd /tmp/sdl3-shim \
 && git checkout "$SDL3_SHIM_COMMIT" \
 && git submodule update --init --recursive \
 && cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DSDL_SDL2_BACKEND=ON \
        -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF \
        -DSDL_PIPEWIRE=OFF -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=OFF \
        -DSDL_SNDIO=OFF -DSDL_OSS=OFF -DSDL_JACK=OFF \
        -DSDL_OFFSCREEN=OFF -DSDL_DUMMYVIDEO=OFF \
        -DSDL_DUMMYAUDIO=OFF -DSDL_DISKAUDIO=OFF \
        -DSDL_VULKAN=OFF -DSDL_GPU=OFF -DSDL_RENDER_GPU=OFF \
        -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_STATIC=OFF \
        -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF \
 && cmake --build build --parallel \
 && mkdir -p /opt/sdl3-shim \
 && cp -L build/libSDL3.so.0 /opt/sdl3-shim/libSDL3.so.0 \
 && rm -rf /tmp/sdl3-shim

# Rusty generates SPIR-V shader headers with Google's glslc.
ARG SHADERC_TAG=v2024.4
RUN git clone --depth 1 --branch "$SHADERC_TAG" https://github.com/google/shaderc.git /tmp/shaderc \
 && cd /tmp/shaderc \
 && ./utils/git-sync-deps \
 && cmake -S . -B build -G Ninja -DSHADERC_SKIP_TESTS=ON -DSHADERC_SKIP_EXAMPLES=ON \
 && cmake --build build --target glslc_exe --parallel \
 && install -m 0755 build/glslc/glslc /usr/local/bin/glslc \
 && rm -rf /tmp/shaderc
