UNAME := $(shell uname)

ifeq ($(UNAME), Linux)
PLATFORM=linux
else ifeq ($(UNAME), Darwin)
PLATFORM=osx
else
PLATFORM=windows
endif

release-build:
	scons platform=$(PLATFORM) target=template_release api_version=4.8

dev-build:
	scons platform=$(PLATFORM) target=template_debug dev_build=yes debug_symbols=yes api_version=4.8

godot-cpp:
	(cd godot-cpp && scons platform=$(PLATFORM) bits=64 generate_bindings=yes api_version=4.8)

format:
	clang-format -i src/*.cpp src/*.h
	gdformat $(shell find -name '*.gd' ! -path './godot-cpp/*' ! -path './modules/godot/*')

clean:
	rm -f src/*.os 
	rm -rf modules/csound/build
	rm -rf addons/csound/bin

compiledb: clean
	scons -c platform=$(PLATFORM) target=template_debug dev_build=yes debug_symbols=yes api_version=4.8 | tee build-log.txt
	scons platform=$(PLATFORM) target=template_debug dev_build=yes debug_symbols=yes api_version=4.8 | tee build-log.txt
	compiledb --parse build-log.txt

SHELL_COMMAND = bash

docker-ubuntu:
	docker build -t godot-csound-ubuntu ./platform/ubuntu

shell-ubuntu: docker-ubuntu
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-ubuntu ${SHELL_COMMAND}

ubuntu: ubuntu-debug ubuntu-release

ubuntu-debug:
	$(MAKE) shell-ubuntu SHELL_COMMAND='./platform/ubuntu/build_debug.sh'

ubuntu-release:
	$(MAKE) shell-ubuntu SHELL_COMMAND='./platform/ubuntu/build_release.sh'

docker-web:
	docker build -t godot-csound-web ./platform/web

shell-web: docker-web
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-web ${SHELL_COMMAND}

web: web-debug web-release

web-debug:
	$(MAKE) shell-web SHELL_COMMAND='./platform/web/build_debug.sh'

web-release:
	$(MAKE) shell-web SHELL_COMMAND='./platform/web/build_release.sh'

docker-mingw:
	docker build -t godot-csound-mingw ./platform/mingw

shell-mingw: docker-mingw
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-mingw ${SHELL_COMMAND}

mingw: mingw-debug mingw-release

mingw-debug:
	$(MAKE) shell-mingw SHELL_COMMAND='./platform/mingw/build_debug.sh'

mingw-release:
	$(MAKE) shell-mingw SHELL_COMMAND='./platform/mingw/build_release.sh'

docker-osxcross:
	docker build -t godot-csound-osxcross ./platform/osxcross

shell-osxcross: docker-osxcross
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-osxcross ${SHELL_COMMAND}

osxcross: oxcross-debug osxcross-release

osxcross-debug:
	$(MAKE) shell-osxcross SHELL_COMMAND='./platform/osxcross/build_debug.sh'

osxcross-release:
	$(MAKE) shell-osxcross SHELL_COMMAND='./platform/osxcross/build_release.sh'

docker-ioscross:
	docker build -t godot-csound-ioscross ./platform/ioscross

shell-ioscross: docker-ioscross
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-ioscross ${SHELL_COMMAND}

ioscross: ioscross-debug ioscross-release

ioscross-debug:
	$(MAKE) shell-ioscross SHELL_COMMAND='./platform/ioscross/build_debug.sh'

ioscross-release:
	$(MAKE) shell-ioscross SHELL_COMMAND='./platform/ioscross/build_release.sh'

docker-android:
	docker build -t godot-csound-android ./platform/android

shell-android: docker-android
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-android ${SHELL_COMMAND}

.PHONY: android

android: android-debug android-release

android-debug:
	$(MAKE) shell-android SHELL_COMMAND='./platform/android/build_debug.sh'

android-release:
	$(MAKE) shell-android SHELL_COMMAND='./platform/android/build_release.sh'

docker-windows:
	docker build -t godot-csound-windows ./platform/windows

shell-windows: docker-windows
	docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-windows powershell

docker-download:
	@docker build -t godot-csound-download ./platform/download

shell-download: docker-download
	@docker run -it --rm -v ${CURDIR}:${CURDIR} -w ${CURDIR} godot-csound-download ${SHELL_COMMAND}

download: docker-download
ifeq (,$(wildcard ./assets/FluidR3_GM.sf2))
	#./scripts/download.sh
endif

all: download ubuntu mingw osxcross ioscross android web 

cgdb:
	cgdb --args $GODOT4 --editor
