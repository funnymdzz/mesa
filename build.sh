#!/usr/bin/bash

set -ex

output="$(pwd)/builds"

sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources || sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources

apt build-dep mesa -y &> /dev/null

apt install git cmake wget python3 build-essential crossbuild-essential-i386 unzip -y &> /dev/null

wget -O sysroot.zip https://github.com/JustCallMeJade2/mesa/actions/runs/33061882886/artifacts/9642589808 &>/dev/null

unzip sysroot.zip

export sysroot="$(pwd)/usr"

cat > cross.txt <<EOF
[binaries]
c = 'i386-linux-gnu-gcc'
cpp = 'i386-linux-gnu-g++'
ar = 'i386-linux-gnu-ar'
strip = 'i386-linux-gnu-strip'
ranlib = 'i386-linux-gnu-ranlib'
ld = 'i386-linux-gnu-ld'
pkg-config = ['env', 'PKG_CONFIG_SYSROOT=$sysroot', 'usr/bin/pkg-config']
llvm-config = 'llvm-config'

[host_machine]
system = 'linux'
cpu_family = 'x86'
cpu = 'i386'
endian = 'little'

[properties]
sys_root = '$sysroot'
pkg_config_libdir = '$sysroot/usr/lib/pkgconfig:$sysroot/usr/share/pkgconfig"
EOF

cat > native.txt <<EOF
[binaries]
c = 'gcc'
cpp = 'g++'
ar = 'ar'
strip = 'strip'
ranlib = 'ranlib'
ld = 'ld'
pkg-config = 'pkg-config'

[host_machine]
system = 'linux'
cpu_family = 'x86_64'
cpu = 'x86_64'
endian = 'little'
EOF

meson setup build \
--cross-file cross.txt \
--native-file native.txt \
-Dbuildtype=release \
-Dplatforms=x11 \
-Dvulkan-drivers=panfrost \
-Dgallium-drivers=panfrost \
-Dglx=disabled \
--prefix $output \
-Dpanfrost-kmds=kbase,panthor \
-Dllvm=enabled \
-Degl=enabled \
-Degl-native-platform=x11

ninja -C build install

zip -r panfrost-exagear.zip builds/
