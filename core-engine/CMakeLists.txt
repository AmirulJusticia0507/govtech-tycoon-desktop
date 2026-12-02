cmake_minimum_required(VERSION 3.20)
project(govtech_core LANGUAGES CXX)
include(CTest)

add_executable(govtech_core src/main.cpp)
target_compile_features(govtech_core PRIVATE cxx_std_20)
set_target_properties(govtech_core PROPERTIES CXX_EXTENSIONS OFF)

if(EMSCRIPTEN)
  set_target_properties(govtech_core PROPERTIES
    SUFFIX ".js"
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_SOURCE_DIR}/../public/wasm")
  target_link_options(govtech_core PRIVATE
    "-sMODULARIZE=1" "-sEXPORT_ES6=1" "-sEXPORT_NAME=createGovtechCore" "-sENVIRONMENT=worker"
    "-sALLOW_MEMORY_GROWTH=1" "-sEXPORTED_FUNCTIONS=['_main','_init_game','_set_seed','_step_tick','_dispatch_command','_get_state_json','_load_state']"
    "-sEXPORTED_RUNTIME_METHODS=['UTF8ToString','ccall']")
endif()

if(BUILD_TESTING)
  add_executable(govtech_core_self_test tests/self_test.cpp)
  target_compile_features(govtech_core_self_test PRIVATE cxx_std_20)
  if(EMSCRIPTEN)
    find_program(NODE_EXECUTABLE node REQUIRED)
    target_link_options(govtech_core_self_test PRIVATE "-sENVIRONMENT=node")
    add_test(NAME govtech_core_self_test COMMAND ${NODE_EXECUTABLE} $<TARGET_FILE:govtech_core_self_test>)
  else()
    add_test(NAME govtech_core_self_test COMMAND govtech_core_self_test)
  endif()
endif()
