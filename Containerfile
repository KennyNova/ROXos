# ROXos: a custom Fedora Atomic desktop built on Bazzite (KDE Plasma, AMD/Intel)

ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite:stable

# Build context: scripts and files that get copied into the image
FROM scratch AS ctx
COPY build_files /build_files
COPY system_files /system_files

# Wallpaper Engine plugin for Plasma, compiled against the same base so library versions match.
# Bazzite excludes Fedora's mesa packages; this throwaway stage needs mesa-libGLU-devel, so excludes are off here.
# Bazzite's ffmpeg comes from negativo17's multimedia repo, so its -devel packages must too.
FROM ${BASE_IMAGE} AS wallpaper-engine
RUN dnf5 install -y --skip-unavailable --setopt=disable_excludes='*' --enable-repo='fedora-multimedia*' \
        git cmake ninja-build gcc-c++ extra-cmake-modules \
        vulkan-headers vulkan-loader-devel mpv-devel lz4-devel \
        plasma-workspace-devel libplasma-devel kf6-plasma-devel kf6-kpackage-devel \
        'cmake(KF6CoreAddons)' 'cmake(KF6Config)' 'cmake(KF6WindowSystem)' 'cmake(KF6I18n)' \
        'cmake(KF6Svg)' 'cmake(KF6GuiAddons)' 'cmake(KF6Notifications)' \
        qt6-qtbase-private-devel qt6-qtdeclarative-devel \
        qt6-qtwebsockets-devel qt6-qtwebchannel-devel && \
    git clone --depth 1 --recurse-submodules --shallow-submodules \
        https://github.com/catsout/wallpaper-engine-kde-plugin.git /src && \
    cmake -S /src -B /src/build -GNinja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DUSE_PLASMAPKG=OFF && \
    cmake --build /src/build && \
    DESTDIR=/out cmake --install /src/build

FROM ${BASE_IMAGE}

COPY --from=wallpaper-engine /out/usr /usr

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build.sh

RUN bootc container lint
