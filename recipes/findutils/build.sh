PKG_CODE="SSTfindu"
VERSION="4.10.0"
URL="https://ftpmirror.gnu.org/gnu/findutils/findutils-4.10.0.tar.xz"
SHA256=""

build_findutils() {
    banner "Building: findutils ${VERSION}"
    local dest="${STAGING}/findutils"
    rm -rf "$dest" "${WORK}/findutils-${VERSION}"

    download "${URL}" "${SOURCES}/findutils-${VERSION}.tar.xz"
    cd "$WORK" && tar xf "${SOURCES}/findutils-${VERSION}.tar.xz"

    # All cross-compile probe overrides (mntent/mnttab headers,
    # getmntent2 probe, working mktime/strerror) come from
    # cross-build-userland/sst-config.cache via std_cross_build.
    std_cross_build findutils "${WORK}/findutils-${VERSION}" "$dest" --disable-year2038 \
        --disable-nls \
        --localstatedir="${PREFIX}/var"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/findutils"
}
