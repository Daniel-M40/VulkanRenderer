# CompileShaders.cmake
# Compiles every .slang file in the shaders/ dir to SPIR-V at build time.
#
# Usage from CMakeLists.txt:
#   include(cmake/CompileShaders.cmake)
#   add_shaders(VulkanRenderer)            # makes the target depend on compiled shaders

# slangc ships with the Vulkan SDK. VULKAN_SDK is set by the SDK installer.
find_program(SLANGC_EXECUTABLE
  NAMES slangc
  HINTS "$ENV{VULKAN_SDK}/Bin" "$ENV{VULKAN_SDK}/bin"
  REQUIRED)                                # hard-fail at configure if not found

function(add_shaders TARGET_NAME)
  set(SHADER_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}/shaders")
  # Output into the build tree (a plain path, NOT a generator expression, so it
  # is valid as an add_custom_command OUTPUT).
  set(SHADER_OUT_DIR "${CMAKE_CURRENT_BINARY_DIR}/shaders")

  file(GLOB SHADER_SOURCES CONFIGURE_DEPENDS "${SHADER_SRC_DIR}/*.slang")

  set(SPV_OUTPUTS "")
  foreach(SHADER ${SHADER_SOURCES})
    get_filename_component(SHADER_NAME ${SHADER} NAME_WE)   # foo.slang -> foo
    set(SPV_FILE "${SHADER_OUT_DIR}/${SHADER_NAME}.spv")

    add_custom_command(
      OUTPUT ${SPV_FILE}
      COMMAND ${CMAKE_COMMAND} -E make_directory ${SHADER_OUT_DIR}
      # -target spirv: emit SPIR-V. All entry points land in one module.
      COMMAND ${SLANGC_EXECUTABLE} ${SHADER} -target spirv -o ${SPV_FILE}
      DEPENDS ${SHADER}
      COMMENT "Compiling shader ${SHADER_NAME}.slang -> ${SHADER_NAME}.spv"
      VERBATIM)

    list(APPEND SPV_OUTPUTS ${SPV_FILE})
  endforeach()

  add_custom_target(${TARGET_NAME}_shaders DEPENDS ${SPV_OUTPUTS})
  add_dependencies(${TARGET_NAME} ${TARGET_NAME}_shaders)

  # After the exe builds, copy compiled shaders next to it so the renderer's
  # relative "shaders/<name>.spv" path resolves at runtime. This DOES allow
  # a generator expression because it runs as a POST_BUILD step on a real target.
  add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
            ${SHADER_OUT_DIR} $<TARGET_FILE_DIR:${TARGET_NAME}>/shaders
    COMMENT "Copying compiled shaders next to executable")
endfunction()