# As x64-osx-luanvil, for Apple Silicon.
include(${CMAKE_CURRENT_LIST_DIR}/x64-osx-luanvil.cmake)
set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_OSX_ARCHITECTURES arm64)
list(APPEND VCPKG_HASH_ADDITIONAL_FILES ${CMAKE_CURRENT_LIST_DIR}/x64-osx-luanvil.cmake)
