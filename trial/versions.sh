# The one place that says what is built. Every script here reads it.
LUANTI_VERSION=5.18.1
LUANTI_COMMIT=d4692a50d06084b2ad422a8c6b050693563225af
# libpq for Windows (on Linux and Mac vcpkg builds it, in the version its commit has).
POSTGRESQL_VERSION=18.7
POSTGRESQL_SHA256=441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd
# The library recipes: the commit Luanti's own vcpkg.json names. manifest/vcpkg.json says it too.
VCPKG_COMMIT=ddf0518c31a259dcc359fd4c7bcb1ce8a27e9855
# The old system Linux is built on: AlmaLinux 8, glibc 2.28.
LINUX_IMAGE=quay.io/pypa/manylinux_2_28_x86_64@sha256:277f0f39fe27975b3e40beaab66f459089f574bd0429b84baa319052a9fada8a
WINDOWS_IMAGE=ubuntu:24.04
