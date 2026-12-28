# As x64's, for ARM64. vcpkg is told of that file, so that it builds anew when it changes.
include(${CMAKE_CURRENT_LIST_DIR}/x64-linux-luanvil.cmake)
set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_HASH_ADDITIONAL_FILES ${CMAKE_CURRENT_LIST_DIR}/x64-linux-luanvil.cmake)
