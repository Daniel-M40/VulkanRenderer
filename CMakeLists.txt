# CMakeLists.txt : VulkanRenderer

cmake_minimum_required(VERSION 3.21)

project(VulkanRenderer LANGUAGES CXX)

# Enable Hot Reload for MSVC compilers if supported.
if(POLICY CMP0141)
  cmake_policy(SET CMP0141 NEW)
  set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT "$<IF:$<AND:$<C_COMPILER_ID:MSVC>,$<CXX_COMPILER_ID:MSVC>>,$<$<CONFIG:Debug,RelWithDebInfo>:EditAndContinue>,$<$<CONFIG:Debug,RelWithDebInfo>:ProgramDatabase>>")
endif()

# Dependencies (installed via vcpkg)
find_package(fmt CONFIG REQUIRED)
find_package(Vulkan REQUIRED)
find_package(glfw3 CONFIG REQUIRED)
find_package(glm CONFIG REQUIRED)
find_package(VulkanMemoryAllocator CONFIG REQUIRED)
find_package(fastgltf CONFIG REQUIRED)
find_path(STB_INCLUDE_DIRS "stb_image.h")

include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/CompileShaders.cmake)


add_executable(VulkanRenderer "src/VulkanRenderer.cpp" "src/VulkanRenderer.h")

add_shaders(VulkanRenderer)

target_compile_features(VulkanRenderer PRIVATE cxx_std_20)

target_link_libraries(VulkanRenderer PRIVATE
  fmt::fmt
  Vulkan::Vulkan
  glfw
  glm::glm
  GPUOpen::VulkanMemoryAllocator
  fastgltf::fastgltf)

target_include_directories(VulkanRenderer PRIVATE ${STB_INCLUDE_DIRS})
target_compile_features(VulkanRenderer PRIVATE cxx_std_20)

target_compile_definitions(VulkanRenderer PRIVATE
  VULKAN_HPP_NO_STRUCT_CONSTRUCTORS
  VULKAN_HPP_DISPATCH_LOADER_DYNAMIC=1
  VULKAN_HPP_HANDLE_ERROR_OUT_OF_DATE_AS_SUCCESS)