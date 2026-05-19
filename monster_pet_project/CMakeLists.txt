cmake_minimum_required(VERSION 3.15)
project(MonsterPetAdapter VERSION 1.0.0)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Опции
option(BUILD_TESTS "Build unit tests" ON)
option(BUILD_DEB_PACKAGE "Build Debian package" ON)

# Определяем архитектуру
execute_process(COMMAND dpkg --print-architecture
    OUTPUT_VARIABLE CPACK_DEBIAN_PACKAGE_ARCHITECTURE
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET)

if(NOT CPACK_DEBIAN_PACKAGE_ARCHITECTURE)
    execute_process(COMMAND uname -m
        OUTPUT_VARIABLE SYSTEM_ARCH
        OUTPUT_STRIP_TRAILING_WHITESPACE)
    if(SYSTEM_ARCH STREQUAL "aarch64")
        set(CPACK_DEBIAN_PACKAGE_ARCHITECTURE "arm64")
    else()
        set(CPACK_DEBIAN_PACKAGE_ARCHITECTURE "amd64")
    endif()
endif()

message(STATUS "Building for architecture: ${CPACK_DEBIAN_PACKAGE_ARCHITECTURE}")

# Исходные файлы
set(SOURCES
    src/monster_pet.cpp
    src/main.cpp
)

# Создаем библиотеку
add_library(monster_pet_lib STATIC src/monster_pet.cpp)
target_include_directories(monster_pet_lib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src)

# Основной исполняемый файл
add_executable(monster_pet src/main.cpp)
target_link_libraries(monster_pet monster_pet_lib)

if(BUILD_TESTS)
    enable_testing()
    
    # Тесты
    add_executable(tests src/test_monster_pet.cpp)
    target_link_libraries(tests monster_pet_lib)
    
    add_test(NAME MonsterPetTests COMMAND tests)
    
    # Для CI/CD - вывод в XML
    if(DEFINED ENV{CI})
        add_test(NAME MonsterPetTestsVerbose COMMAND tests --verbose)
    endif()
endif()

# Установка для deb-пакета
install(TARGETS monster_pet DESTINATION /usr/local/bin)

if(BUILD_DEB_PACKAGE)
    # Настройка CPack
    set(CPACK_GENERATOR "DEB")
    set(CPACK_DEBIAN_PACKAGE_MAINTAINER "GitHub Actions <actions@github.com>")
    set(CPACK_PACKAGE_NAME "monster-pet-adapter")
    set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
    set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Monster to Pet Adapter Pattern Demo")
    set(CPACK_PACKAGE_DESCRIPTION "A demonstration of the Adapter design pattern in C++")
    set(CPACK_DEBIAN_PACKAGE_DEPENDS "")
    set(CPACK_DEBIAN_PACKAGE_SECTION "utils")
    set(CPACK_DEBIAN_PACKAGE_PRIORITY "optional")
    set(CPACK_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}_${CPACK_PACKAGE_VERSION}_${CPACK_DEBIAN_PACKAGE_ARCHITECTURE}")
    
    include(CPack)
endif()
cat > Doxyfile << 'EOF'
PROJECT_NAME           = "Monster Pet Adapter"
PROJECT_NUMBER         = 1.0.0
PROJECT_BRIEF          = "Adapter Pattern Implementation in C++"
OUTPUT_DIRECTORY       = docs
INPUT                  = src
RECURSIVE              = YES
FILE_PATTERNS          = *.h *.cpp
EXTRACT_ALL            = YES
EXTRACT_PRIVATE        = YES
EXTRACT_STATIC         = YES
GENERATE_HTML          = YES
GENERATE_LATEX         = NO
SOURCE_BROWSER         = YES
INLINE_SOURCES         = YES
STRIP_CODE_COMMENTS    = NO
REFERENCED_BY_RELATION = YES
REFERENCES_RELATION    = YES
USE_MDFILE_AS_MAINPAGE = README.md
