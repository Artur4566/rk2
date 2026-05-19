cmake_minimum_required(VERSION 3.10)
project(MySumLib)
add_library(sum_lib STATIC sum.cpp)
target_include_directories(sum_lib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
