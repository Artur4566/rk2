#!/bin/bash

# Создание deb-пакета вручную
PACKAGE_NAME="monster-pet-adapter"
VERSION="1.0.0"
ARCH="amd64"
DEB_ROOT="deb_root"

echo "Creating Debian package manually..."

# Очистка
rm -rf ${DEB_ROOT}
rm -f ${PACKAGE_NAME}_${VERSION}_${ARCH}.deb

# Создание структуры deb-пакета
mkdir -p ${DEB_ROOT}/DEBIAN
mkdir -p ${DEB_ROOT}/usr/local/bin

# Копирование бинарного файла
cp build/monster_pet ${DEB_ROOT}/usr/local/bin/

# Создание control файла
cat > ${DEB_ROOT}/DEBIAN/control << CONTROL
Package: ${PACKAGE_NAME}
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: ${ARCH}
Maintainer: Developer <developer@example.com>
Description: Monster to Pet Adapter Pattern Demo
 A demonstration of static and dynamic adapter patterns in C++
 This package includes the monster_pet application.
CONTROL

# Создание postinst скрипта (опционально)
cat > ${DEB_ROOT}/DEBIAN/postinst << 'POSTINST'
#!/bin/bash
chmod +x /usr/local/bin/monster_pet
echo "Monster Pet Adapter installed successfully!"
POSTINST
chmod +x ${DEB_ROOT}/DEBIAN/postinst

# Сборка deb-пакета
dpkg-deb --build ${DEB_ROOT} ${PACKAGE_NAME}_${VERSION}_${ARCH}.deb

# Очистка
rm -rf ${DEB_ROOT}

echo "Debian package created: ${PACKAGE_NAME}_${VERSION}_${ARCH}.deb"
ls -lh ${PACKAGE_NAME}_${VERSION}_${ARCH}.deb
