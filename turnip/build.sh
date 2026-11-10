#!/bin/bash
# Rebuild vulkan.adreno.so (Mesa Turnip, msm KMD) for arm64 and arm from external/mesa3d.
# Needs a finished Android build of this product (NDK sysroot, bionic crt objects, vendor
# libdrm) and host cmake/g++/pkg-config. Run from the Android tree root: bash <this>/build.sh
set -e
Y=$PWD
OUT=$Y/out/target/product/vayu
C=$Y/prebuilts/clang/host/linux-x86/clang-r584948b
SR=$Y/out/soong/ndk/sysroot
HERE=$Y/device/xiaomi/vayu/turnip
T=${TURNIP_WORK:-$Y/out/turnip}
mkdir -p $T/bin

# host tools: meson, mako, ninja in a venv; glslang >= 12.2 from the tree
[ -x $T/venv/bin/meson ] || { python3 -m venv $T/venv; $T/venv/bin/pip install -q meson mako pyyaml packaging ninja; }
export PATH=$T/bin:$T/venv/bin:$PATH
export PYTHONDONTWRITEBYTECODE=1
if [ ! -x $T/bin/glslangValidator ]; then
    cmake -S $Y/external/deqp-deps/glslang -B $T/glslang -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DENABLE_OPT=OFF -DGLSLANG_TESTS=OFF -DALLOW_EXTERNAL_SPIRV_TOOLS=OFF
    cmake --build $T/glslang --target glslang-standalone
    cp $T/glslang/StandAlone/glslang $T/bin/glslangValidator
fi

build() {  # <name> <triple> <bionic arch dir pattern> <libc++ arch> <vendor lib dir> <cpu_family> <cpu>
    local n=$1 W=$T/$1
    mkdir -p $W/crt $W/lib $W/pc
    cp $OUT/vendor/$5/libdrm.so $W/lib/
    for o in crtbegin_dynamic crtend_android crtbegin_so crtend_so; do
        cp "$(find $Y/out/soong/.intermediates/bionic/libc/$o -name $o.o -path "*$3*" |
            grep -v 'hwasan\|vendor\|product\|recovery\|ramdisk' | head -1)" $W/crt/
    done
    cat > $W/pc/libdrm.pc <<PC
Name: libdrm
Description: AOSP external/libdrm (vendor)
Version: 2.4.124
Libs: -L$W/lib -ldrm
Cflags: -I$Y/external/libdrm -I$Y/external/libdrm/include/drm
PC
    cat > $W/cross.ini <<INI
[binaries]
c = ['$C/bin/clang', '--target=$2', '--sysroot=$SR', '-B$W/crt']
cpp = ['$C/bin/clang++', '--target=$2', '--sysroot=$SR', '-B$W/crt', '-nostdinc++', '-isystem', '$C/include/c++/v1']
ar = '$C/bin/llvm-ar'
strip = '$C/bin/llvm-strip'
c_ld = 'lld'
cpp_ld = 'lld'
pkg-config = '/usr/bin/pkg-config'

[built-in options]
cpp_link_args = ['-nostdlib++', '$C/android_libc++/ndk/$4/lib/libc++_static.a', '$C/android_libc++/ndk/$4/lib/libc++abi.a', '-L$C/runtimes_ndk_cxx/$4']
c_link_args = ['-L$C/runtimes_ndk_cxx/$4']

[properties]
pkg_config_libdir = '$W/pc'
needs_exe_wrapper = true

[host_machine]
system = 'android'
cpu_family = '$6'
cpu = '$7'
endian = 'little'
INI
    rm -rf $W/build
    (cd $Y/external/mesa3d && meson setup $W/build --cross-file $W/cross.ini -Dbuildtype=release \
        -Dplatforms=android -Dplatform-sdk-version=35 -Dandroid-stub=true \
        -Dandroid-libbacktrace=disabled -Dgallium-drivers= -Dvulkan-drivers=freedreno \
        -Dfreedreno-kmds=msm -Degl=disabled -Dgbm=disabled -Dglx=disabled -Dopengl=false \
        -Dgles1=disabled -Dgles2=disabled -Dllvm=disabled -Dzstd=disabled -Dexpat=disabled \
        -Dxmlconfig=disabled -Db_lto=false)
    ninja -C $W/build src/freedreno/vulkan/libvulkan_freedreno.so
    $C/bin/llvm-strip --strip-unneeded -o $HERE/$n/vulkan.adreno.so \
        $W/build/src/freedreno/vulkan/libvulkan_freedreno.so
}

build arm64 aarch64-linux-android31 android_arm64_ aarch64 lib64 aarch64 armv8
build arm armv7a-linux-androideabi31 android_arm_ arm lib arm armv7

# meson downloads fallback subprojects into the Mesa tree; their Android.mk files break the
# Android build, so remove everything it left behind (all git-ignored).
git -C $Y/external/mesa3d clean -fdXq
