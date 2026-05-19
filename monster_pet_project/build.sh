#!/bin/bash

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}=== Monster Pet Adapter Build System ===${NC}"

# Определяем архитектуру системы
SYSTEM_ARCH=$(dpkg --print-architecture 2>/dev/null || uname -m)
if [ "$SYSTEM_ARCH" = "aarch64" ]; then
    SYSTEM_ARCH="arm64"
fi

echo -e "${BLUE}System architecture: ${SYSTEM_ARCH}${NC}"

clean() {
    echo -e "${YELLOW}Cleaning...${NC}"
    rm -rf build
    rm -f *.deb
    rm -rf deb_root
}

configure() {
    echo -e "${GREEN}Configuring CMake...${NC}"
    mkdir -p build
    cd build
    cmake .. -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTS=ON
    cd ..
}

build() {
    echo -e "${GREEN}Building project...${NC}"
    cd build
    make -j$(nproc)
    cd ..
}

test() {
    echo -e "${GREEN}Running tests...${NC}"
    cd build
    echo -e "${BLUE}Running CTest...${NC}"
    ctest --output-on-failure
    TEST_RESULT=$?
    
    echo -e "${BLUE}Running standalone tests...${NC}"
    if [ -f ./tests ]; then
        ./tests
    fi
    
    cd ..
    
    if [ $TEST_RESULT -eq 0 ]; then
        echo -e "${GREEN}✓ All tests passed!${NC}"
    else
        echo -e "${RED}✗ Tests failed!${NC}"
        exit 1
    fi
}

package() {
    echo -e "${GREEN}Creating Debian package for architecture: ${SYSTEM_ARCH}...${NC}"
    
    if [ ! -f build/monster_pet ]; then
        echo -e "${RED}Binary file not found! Build first.${NC}"
        exit 1
    fi
    
    PACKAGE_NAME="monster-pet-adapter"
    VERSION="1.0.0"
    ARCH="${SYSTEM_ARCH}"
    DEB_ROOT="deb_root"
    
    rm -rf ${DEB_ROOT}
    
    mkdir -p ${DEB_ROOT}/DEBIAN
    mkdir -p ${DEB_ROOT}/usr/local/bin
    
    cp build/monster_pet ${DEB_ROOT}/usr/local/bin/
    chmod 755 ${DEB_ROOT}/usr/local/bin/monster_pet
    
    cat > ${DEB_ROOT}/DEBIAN/control << CONTROL
Package: ${PACKAGE_NAME}
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: ${ARCH}
Maintainer: Developer <developer@example.com>
Description: Monster to Pet Adapter Pattern Demo
 A demonstration of the Adapter design pattern in C++
 This application shows how to adapt Monster classes to Pet interface
 using both static (compile-time) and dynamic (run-time) adapters.
CONTROL
    
    # Создаем пакет ВНУТРИ папки build
    dpkg-deb --build ${DEB_ROOT} build/${PACKAGE_NAME}_${VERSION}_${ARCH}.deb 2>&1
    
    if [ -f build/${PACKAGE_NAME}_${VERSION}_${ARCH}.deb ]; then
        echo -e "${GREEN}✓ Package created: build/${PACKAGE_NAME}_${VERSION}_${ARCH}.deb${NC}"
        ls -lh build/${PACKAGE_NAME}_${VERSION}_${ARCH}.deb
        
        # Также копируем в корень для удобства
        cp build/${PACKAGE_NAME}_${VERSION}_${ARCH}.deb .
        echo -e "${GREEN}✓ Package also copied to: ${PACKAGE_NAME}_${VERSION}_${ARCH}.deb${NC}"
    else
        echo -e "${RED}✗ Failed to create package!${NC}"
        exit 1
    fi
    
    rm -rf ${DEB_ROOT}
}

run_demo() {
    echo -e "${GREEN}Running demo application...${NC}"
    echo -e "${BLUE}==================== OUTPUT ====================${NC}"
    ./build/monster_pet
    echo -e "${BLUE}================================================${NC}"
}

info() {
    echo -e "${GREEN}=== Build Information ===${NC}"
    echo -e "Project: Monster Pet Adapter"
    echo -e "Version: 1.0.0"
    echo -e "Architecture: ${SYSTEM_ARCH}"
    echo -e "Binary: build/monster_pet"
    
    if [ -f build/*.deb ]; then
        echo -e "Package: build/$(ls build/*.deb 2>/dev/null | head -1 | xargs basename)"
        echo -e "Package also in current directory: $(ls *.deb 2>/dev/null)"
    fi
}

main() {
    clean
    configure
    build
    test
    package
    run_demo
    info
    
    echo -e "${GREEN}=== Build completed successfully! ===${NC}"
    echo -e "${YELLOW}To install the package:${NC}"
    echo -e "  sudo dpkg -i $(ls *.deb 2>/dev/null | head -1)"
    echo -e "  OR"
    echo -e "  sudo dpkg -i build/$(ls build/*.deb 2>/dev/null | head -1 | xargs basename)"
    echo -e "${YELLOW}To remove the package:${NC}"
    echo -e "  sudo dpkg -r monster-pet-adapter"
}

main "$@"
