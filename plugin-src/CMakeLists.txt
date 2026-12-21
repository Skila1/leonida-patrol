cmake_minimum_required(VERSION 3.24)
project(LeonidaNative LANGUAGES CXX)

# SDK kit: VISE-Offline-Luau-0.1.0-windows-x64 (pass -DCMAKE_PREFIX_PATH=<kit>)
find_package(VISE CONFIG REQUIRED)

add_library(leonida_native MODULE src/main.cpp src/scarlett.cpp)
target_link_libraries(leonida_native PRIVATE vise::sdk_cpp)
set_target_properties(leonida_native PROPERTIES PREFIX "" SUFFIX ".asi")

if(MSVC)
    target_compile_options(leonida_native PRIVATE /W4 /permissive- /utf-8)
endif()

# The shipped inventory plugin is newer than the published source. Keep it intact.
add_library(leonida_outfit MODULE src/outfit.cpp src/scarlett.cpp)
target_link_libraries(leonida_outfit PRIVATE vise::sdk_cpp)
target_compile_features(leonida_outfit PRIVATE cxx_std_17)
set_target_properties(leonida_outfit PROPERTIES PREFIX "" SUFFIX ".asi" MSVC_RUNTIME_LIBRARY "MultiThreaded")
if(MSVC)
    target_compile_options(leonida_outfit PRIVATE /W4 /permissive- /utf-8 /Gy)
    target_link_options(leonida_outfit PRIVATE /OPT:REF /INCREMENTAL:NO)
endif()
