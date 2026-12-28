set(VCPKG_TARGET_ARCHITECTURE x64)
set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_CMAKE_SYSTEM_NAME Linux)
set(VCPKG_BUILD_TYPE release)

# curl would remember where the computer it is built on keeps its certificates. With none given it
# asks OpenSSL, which looks in /etc/ssl (cert.pem, then certs/).
if(PORT STREQUAL "curl")
	list(APPEND VCPKG_CMAKE_CONFIGURE_OPTIONS -DCURL_CA_BUNDLE=none -DCURL_CA_PATH=none)
endif()

# OpenSSL would read the player's /etc/ssl/openssl.cnf, written for the system's own OpenSSL. On
# openSUSE ours doesn't understand it, and every https download fails with "Out of memory".
set(OPENSSL_NO_AUTOLOAD_CONFIG ON)
