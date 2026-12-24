#!/bin/bash

. scripts/lib.sh

cd "$GITHUB_WORKSPACE" || exit 1

# not checked out by default, Android builds ref_gles1 and ref_gl4es
git submodule update --init --checkout 3rdparty/nanogl 3rdparty/gl4es/gl4es || exit 1

BUILD_ONCE_RUN_WITH_SPECIFIC_RUNTIME_VERSION="jbrsdk-21.0.10-linux-x64-b1163.110"

echo "Download JDK 17"
wget https://cache-redirector.jetbrains.com/intellij-jbr/$BUILD_ONCE_RUN_WITH_SPECIFIC_RUNTIME_VERSION.tar.gz -qO- | tar -xzf - || exit 1
mv $BUILD_ONCE_RUN_WITH_SPECIFIC_RUNTIME_VERSION java

export JAVA_HOME=$GITHUB_WORKSPACE/java
export PATH=$PATH:$JAVA_HOME/bin

echo "Download hlsdk-portable"
git clone --depth 1 --recursive https://github.com/FWGS/hlsdk-portable -b mobile_hacks 3rdparty/hlsdk-portable || exit 1

echo "Download SDL"
pushd 3rdparty || exit 1
wget "https://github.com/libsdl-org/SDL/releases/download/release-$SDL_VERSION/SDL2-$SDL_VERSION.tar.gz" -qO- | tar -xzf - || exit 1
mv "SDL2-$SDL_VERSION" SDL
popd || exit 1

echo "Download FFmpeg"
mkdir -p 3rdparty/ffmpeg || exit 1
for ABI in armeabi-v7a:arm32 arm64-v8a:arm64 x86:i386; do
	FFMPEG_ARCHIVE=$(GH_CPU_ARCH="${ABI#*:}" get_ffmpeg_archive)
	wget "https://github.com/FWGS/FFmpeg-Builds/releases/download/latest/$FFMPEG_ARCHIVE.tar.xz" -qO- | tar -xJf - -C 3rdparty/ffmpeg || exit 1
	mv "3rdparty/ffmpeg/$FFMPEG_ARCHIVE" "3rdparty/ffmpeg/${ABI%%:*}"
done

echo "Download Android SDK"
mkdir -p sdk || exit 1
pushd sdk || exit 1
wget https://dl.google.com/android/repository/commandlinetools-linux_latest.zip -qO sdk.zip || exit 1
unzip -q sdk.zip || exit 1
mv cmdline-tools tools
mkdir -p cmdline-tools
mv tools cmdline-tools/tools
unset ANDROID_SDK_ROOT
export ANDROID_HOME=$GITHUB_WORKSPACE/sdk
export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/tools/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/tools/bin
popd || exit 1

echo "Downloading and Check the Package if installed"
android sdk install build-tools/36.0.0 platform-tools platforms/android-35
android sdk list --all
