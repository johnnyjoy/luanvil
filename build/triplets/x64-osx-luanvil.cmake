# As x64-linux-luanvil, for an Intel Mac. The official app too is for macOS 12.3 and newer.
include(${CMAKE_CURRENT_LIST_DIR}/x64-linux-luanvil.cmake)
set(VCPKG_CMAKE_SYSTEM_NAME Darwin)
set(VCPKG_OSX_ARCHITECTURES x86_64)
set(VCPKG_OSX_DEPLOYMENT_TARGET 12.3)
set(VCPKG_HASH_ADDITIONAL_FILES ${CMAKE_CURRENT_LIST_DIR}/x64-linux-luanvil.cmake)
