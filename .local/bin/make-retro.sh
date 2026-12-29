#!/bin/bash
#
# My compile script for RetroArch targeted for Debian Trixie console,
# but can run off a Pi 5 desktop (vk_wayland context)
#

if [ "$1" = "deps" ]; then
	# toolchain add-ons
	sudo apt install autoconf automake bind9-dnsutils bison build-essential check cmake code
		doxygen flex git graphviz imagemagick libtool mesa-utils meson micro nasm ninja-build \
		pkg-config python3-dev python3-mako python3-pip texinfo valgrind vim wget yasm
	# toolchain libraries
	#sudo apt install libasound2-dev libass-dev libassimp-dev libavcodec-dev libavdevice-dev \
	#	libavfilter-dev libavformat-dev libavutil-dev libcec6 libdrm* \
	#	libelf-dev libevdev-dev libflac-dev libfreetype6-dev libgbm-dev libgbm1 libgmp-dev \
	#	libgnutls28-dev libhidapi* libmbedtls*-dev libmp3lame-dev libmpv* libopenal-dev \
	#	libopencore-amrnb-dev libopencore-amrwb-dev libopus-dev librtmp-dev libsixel-dev \
	#	libsnappy-dev libsoxr-dev libsqlite3-dev libssh-dev libssl-dev libswresample-dev \
	#	libswscale-dev libsystemd-dev libudev-dev libunwind-dev libusb-1.0-0-dev libv4l-dev \
	#	libva-dev libvdpau-dev libvkd3d-dev libvo-amrwbenc-dev libvorbis-dev libwebp-dev \
	#	libx264-dev libx265-dev libxcb-shape0-dev libxcb-shm0-dev libxcb-xfixes0-dev \
	#	libxcb1-dev libxml2-dev libzstd-dev lzma-dev qtbase5-dev vc-dev yasm zlib1g-dev
	sudo apt install libasound2-dev libass-dev libavcodec-dev \
		libavfilter-dev libavformat-dev libavutil-dev libcec-dev libdrm* libflac-dev \
		libgpiod-dev libhidapi-dev libpipewire-0.3-dev libsixel-dev libsystemd-dev \
		libx264-dev libx265-dev libxtst-dev
	# SDL
	sudo apt install libsdl-image1.2-dev libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev \
		libsdl2-net-dev libsdl2-ttf-dev spirv-tools
	# X11
	#sudo apt install libffi-dev libpciaccess-dev libpthread-stubs0-dev libx11-dev libx11-xcb-dev \
	#	libxcb*-dev libxcursor-dev libxdamage-dev libxext-dev libxfixes-dev libxkbcommon-dev \
	#	libxinerama-dev libxrandr-dev libxshmfence-dev libxxf86vm-dev x11proto-dri2-dev \
	#	x11proto-present-dev x11proto-randr-dev x11proto-xext-dev xutils-dev
	# OpenGL
	sudo apt install libegl-dev
	#sudo apt install glslang-dev glslang-tools libegl-dev libegl-mesa0 libegl1 libegl1-mesa \
	#	libegl1-mesa-dev libgles2 libgles2-mesa libgles2-mesa-dev
	# Vulkan
	sudo apt install libvulkan-dev libvulkan1 mesa-common-dev mesa-vulkan-drivers \
		vulkan-tools vulkan-validationlayers-dev
	# Wayland
	sudo apt install libwayland-dev libwayland-egl-backend-dev wayland-protocols wayland-utils
	# needed for Daphne 32-bit build -- replaced by hypseus
	#sudo apt install libglew2.2:armhf libsdl1.2debian:armhf libvorbisfile3:armhf
	# needed toys
	sudo apt install 0ad 7kaa* angband* barrage basic256 bsdgames btanks extremetuxracer \
		fluid-soundfont-gs fonts-noto-color-emoji fs-uae gl-117* gnubg gpm iagno linuxlogo \
		mame* moria mplayer-gui mpv nestopia neverball neverputt pysol* stella timidity \
		vice vlc widelands
	# more toys
	sudo apt install btop cc65 cc65-doc clinfo dialog drm-info dstat fastfetch fbi flatpak \
		gamemode jq lastlog2 libdrm-tests libxml2-utils mc rclone socat tmux wtype xq zenity

	sudo apt update && sudo apt upgrade
	sudo rpi-eeprom-update -a
	sudo rpi-update

	vulkaninfo | grep Info || exit
fi

cd ~
[ -d build ] || mkdir build

echo 
echo " 1) RetroArch           11) MAME 2003+     21) Phillips CDi"
echo " 2) EmulationStation    12) MAME           22) SNES (Pi 4)"
echo " 3) Atari 800           13) NES            23) Atari 2600 (new)"
echo " 4) SNES (Pi 5)         14) N64            24) Commodore 8-bit"
echo " 5) Game Boy + Color    15) SuperGrafX     25) Sharp X68000"
echo " 6) Game Boy Advance    16) Neo Geo CD     26) Super Project"
echo " 7) GameCube            17) 3DO            27) Virtual Pinball X"
echo " 8) FBNeo (Light)       18) PlayStation    "
echo " 9) Dreamcast           19) PSP            "
echo "10) Genesis             20) Amiga          "
echo 
echo -n "Rebuild which core(s)? "
read cores

cores=$( echo $cores | tr ',' ' ' )

for core in $cores; do

cd ~/build

case $core in
1)	
[ -d RetroArch ] || git clone https://github.com/libretro/RetroArch
cd RetroArch

if git pull ; then
	#cp -v ~/Documents/led_sys_linux.c led/drivers/
	#sed -i 's|\| VK_IMAGE_USAGE_SAMPLED_BIT;|;|' gfx/common/vulkan_common.c

	echo -n "Rebuild RetroArch? "
	read yn

	if [ "$yn" = "d" ]; then
		make clean
		./configure --prefix="${HOME}/.local" \
			--enable-kms --enable-vulkan \
			--disable-qt --disable-wayland --disable-x11
		make DEBUG=1 GL_DEBUG=1 VULKAN_DEBUG=1 -j$(nproc)
	fi

	if [ "$yn" = "y" ]; then
		make clean
	#		--enable-dynamic_egl \
		CFLAGS='-O2 -march=armv8-a -mcpu=cortex-a72 -mtune=cortex-a72' \
		CXXFLAGS="${CFLAGS}" \
		./configure --prefix="${HOME}/.local" \
			--disable-floathard --disable-neon --disable-rewind \
			--disable-caca --disable-cheats --disable-langextra \
			--disable-dispmanx --disable-opengl1 --disable-sdl --disable-sdl2 \
			--disable-libusb --disable-parport --disable-roar --disable-winrawinput \
			--disable-d3d9 --disable-dinput --disable-dsound --disable-rsound \
			--disable-jack --disable-mpv --disable-oss --disable-tinyalsa \
			--disable-vg --disable-x11 --disable-xshm --disable-xvideo \
			--disable-v4l2 --disable-videoprocessor \
			--enable-cheevos --enable-command --enable-lua --enable-networking \
			--enable-materialui --enable-ozone --enable-pix16 --enable-rgui --enable-xmb \
			--enable-kms --enable-opengl --enable-qt --enable-sixel --enable-wayland \
			--enable-opengles --enable-opengles3 --enable-opengles3_1 --enable-opengles3_2 \
			--enable-opengl_core --enable-sdl3 --enable-vulkan --enable-vulkan_display \
			--enable-alsa --enable-bluetooth --enable-ffmpeg --enable-webmplayer \
			--enable-crtswitchres --enable-networkgamepad --enable-pipewire --enable-pulse \
			--enable-dbus --enable-hid --enable-rpiled --enable-udev \
			--enable-record_vulkan --enable-shaderpipeline --enable-ssl --enable-systemd --enable-wifi \
			--enable-threads --enable-thread_storage --enable-zlib \
		|| exit

		if time make -j4 ; then
			COMMIT=$( ./retroarch --version | grep ^Version | awk -F'(' '{ print $2 }' | awk '{ print $2 }' | tr -d ')' )
			make install
			mv -v ~/.local/bin/retroarch-cg2glsl /retroarch/bin/
			mv -v ~/.local/bin/retroarch "/retroarch/bin/older/retroarch-${COMMIT}"
			strip -o /retroarch/bin/retroarch "/retroarch/bin/older/retroarch-${COMMIT}"
			find /retroarch/bin -mtime +5 -name "retroarch-*" -exec rm -fv {} \;
			gio trash ~/.local/share/applications/com.libretro.RetroArch.desktop \
			|| rm -fv ~/.local/share/applications/com.libretro.RetroArch.desktop
		fi
	fi
fi
	;;
2)	
if [ ! -d batocera-emulationstation ]; then
	git clone --recursive https://github.com/batocera-linux/batocera-emulationstation.git
	cd batocera-emulationstation
	git submodule init
	git submodule update
	cd -
fi

cd batocera-emulationstation
rm -rf locale/lang/* 

if git pull ; then
	ls -lh /retroarch/bin/emulationstation
	echo -n "Rebuild EmulationStation? "
	read yn

	if [ "$yn" = "y" ]; then
		#issue 2265:
		#micro ~/build/batocera-emulationstation/es-core/src/Settings.cpp
		#cmake -DUSE_MESA_GLES=On -DGLES3=On -DENABLE_PULSE=On -DDISABLE_KODI=On . &> cmake.log
		cmake -DBATOCERA=OFF -DCHEEVOS_DEV_LOGIN="z=magapi&y=n4OBTnalzxDECIVXNU8LS1mijqJpSqmj" -DGLES3=On -DENABLE_PULSE=On -DDISABLE_KODI=On . &> cmake.log
		if time make -j4 ; then
			mv -v /retroarch/bin/emulationstation /retroarch/bin/older/
			#cp -v emulationstation /retroarch/bin/
			strip -o /retroarch/bin/emulationstation emulationstation
			ls -l /retroarch/bin/older/emulationstation /retroarch/bin/emulationstation
			rsync -acv resources /retroarch/
		fi
	fi
else
	rm -fv locale/emulationstation2.pot
	echo "try again?"
fi
	;;
3)	
[ -d libretro-atari800 ] || git clone https://github.com/libretro/libretro-atari800
cd libretro-atari800
if git pull ; then
	ls -lh /retroarch/cores/atari800_libretro.so
	echo -n "Rebuild Atari 800 core? "
	read yn

	if [ "$yn" = "y" ]; then
		make clean
		time make -j4
		cp -v atari800_libretro.so /retroarch/cores/
	fi
fi
	;;
4)	
ls -lh /retroarch/cores/bsnes-jg_libretro.so
echo -n "Rebuild SNES (bsnes-jg) core for Pi 5? "
read yn

if [ "$yn" = "y" ]; then
	[ -d bsnes-jg ] || git clone https://github.com/libretro/bsnes-jg
	cd bsnes-jg
	git pull

	cd libretro
	make clean
	time make -j4
	cp -v bsnes-jg_libretro.so /retroarch/cores/
fi
	;;
5)	
ls -lh /retroarch/cores/gambatte_libretro.so
echo -n "Rebuild Game Boy + Color core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d gambatte-libretro ] || git clone https://github.com/libretro/gambatte-libretro
	cd gambatte-libretro
	git pull

	time make -j4 -f Makefile.libretro
	cp -v gambatte_libretro.so /retroarch/cores/
fi
	;;
6)	
ls -lh /retroarch/cores/gpsp_libretro.so
echo -n "Rebuild Game Boy Advance core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d gpsp ] || git clone https://github.com/libretro/gpsp
	cd gpsp
	git pull

	make clean
	time make -j4
	cp -v gpsp_libretro.so /retroarch/cores/
fi
	;;
7)
ls -lh /retroarch/cores/dolphin_libretro.so
echo -n "Rebuild Dolphin core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d dolphin ] || git clone https://github.com/libretro/dolphin
	cd dolphin
	git pull
	git submodule update --init --recursive

	[ -d build ] && rm -rf build
	mkdir build
	cd build
	cmake -DLIBRETRO=ON -DENABLE_TESTS=OFF -DENABLE_X11=OFF -DUSE_MGBA=OFF -DUSE_RETRO_ACHIEVEMENTS=ON ..
	make clean
	time make -j4 && cp -v dolphin_libretro.so /retroarch/cores/
fi
	;;
8)	
ls -lh /retroarch/cores/fbneo_libretro.so
echo -n "Rebuild FinalBurn Neo (Light) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d FBNeo ] || git clone https://github.com/libretro/FBNeo
	cd FBNeo
	git pull

	make -j4 -C src/burner/libretro LIGHT=1 generate-files-clean
	make -j4 -C src/burner/libretro LIGHT=1 generate-files
	make -j4 -C src/burner/libretro LIGHT=1
	cp -v src/burner/libretro/fbneo_libretro.so /retroarch/cores/
fi
	;;
9)	
ls -lh /retroarch/cores/flycast_libretro.so
echo -n "Rebuild Flycast (Dreamcast) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d flycast ] || git clone --recursive https://github.com/flyinghead/flycast.git

	cd flycast
	git pull

	[ -d build ] && rm -rf build
	mkdir build && cd build
	cmake -DLIBRETRO=ON -DUSE_OPENGL=ON -DUSE_GLES3=ON -DUSE_VULKAN=ON ..
	time make -j4

	cp -v flycast_libretro.so /retroarch/cores/
fi
	;;
10)	
ls -lh /retroarch/cores/genesis_plus_gx_libretro.so
echo -n "Rebuild Genesis Plus GX core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d Genesis-Plus-GX ] || git clone https://github.com/libretro/Genesis-Plus-GX
	cd Genesis-Plus-GX
	git pull

	time make -j4 -f Makefile.libretro
	cp -v genesis_plus_gx_libretro.so /retroarch/cores/
fi
	;;
11)	
ls -lh /retroarch/cores/mame2003_plus_libretro.so
echo -n "Rebuild MAME 2003-plus core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d mame2003-plus-libretro ] || git clone https://github.com/libretro/mame2003-plus-libretro
	cd mame2003-plus-libretro
	git pull

	time make -j4
	cp -v mame2003_plus_libretro.so /retroarch/cores/
fi
	;;
12)	
ls -lh /retroarch/cores/mame_libretro.so
echo -n "Rebuild MAME core (~6 hours)? "
read yn

if [ "$yn" = "y" ]; then
	[ -d mame ] || git clone https://github.com/libretro/mame
	cd mame
	git pull

	make clean
	time make -j4 -f Makefile.libretro && cp -v mame_libretro.so /retroarch/cores/
fi
	;;
13)	
ls -lh /retroarch/cores/mesen_libretro.so
echo -n "Rebuild Mesen (NES) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d Mesen ] || git clone https://github.com/libretro/Mesen
	cd Mesen
	git pull

	cd Libretro
	time make -j4
	cp -v mesen_libretro.so /retroarch/cores/
fi
	;;
14)	
ls -lh /retroarch/cores/mupen64plus_next_libretro.so
echo -n "Rebuild Mupen64Plus-Next core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d mupen64plus-libretro-nx ] || git clone https://github.com/libretro/mupen64plus-libretro-nx
	cd mupen64plus-libretro-nx
	git pull

	make clean
	#time HAVE_PARALLEL_RDP=1 HAVE_PARALLEL_RSP=1 HAVE_THR_AL=1 HAVE_LLE=1 make -j4
	time make -j4 FORCE_GLES3=1
	cp -v mupen64plus_next_libretro.so /retroarch/cores/
fi
	;;
15)	
ls -lh /retroarch/cores/mednafen_pce_libretro.so
echo -n "Rebuild NEC PC Engine TG16-SuperGrafX (beetle fork) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d beetle-pce-libretro ] || git clone https://github.com/libretro/beetle-pce-libretro
	cd beetle-pce-libretro
	git pull

	make clean
	time make -j4 -f Makefile
	cp -v mednafen_pce_libretro.so /retroarch/cores/
fi
	;;
16)	
ls -lh /retroarch/cores/neocd_libretro.so
echo -n "Rebuild Neo Geo CD (SNK) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d neocd_libretro ] || git clone https://github.com/libretro/neocd_libretro
	cd neocd_libretro
	git pull

	make clean
	time make -j4 -f Makefile
	cp -v neocd_libretro.so /retroarch/cores/
fi
	;;
17)	
ls -lh /retroarch/cores/opera_libretro.so
echo -n "Rebuild Opera (3DO) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d opera-libretro ] || git clone https://github.com/libretro/opera-libretro
	cd opera-libretro
	git pull

	make clean
	time make -j4
	cp -v opera_libretro.so /retroarch/cores/
fi
	;;
18)	
ls -lh /retroarch/cores/pcsx_rearmed_libretro.so
echo -n "Rebuild PCSX Rearmed (PlayStation) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d pcsx_rearmed ] || git clone https://github.com/libretro/pcsx_rearmed
	cd pcsx_rearmed
	git pull

	make clean
	time make -j4 -f Makefile.libretro
	cp -v pcsx_rearmed_libretro.so /retroarch/cores/
fi
	;;
19)	
ls -lh /retroarch/cores/ppsspp_libretro.so
echo -n "Rebuild PPSSPP core only (using Super Project)? "
read yn

if [ "$yn" = "y" ]; then
	if [ ! -d libretro-super ]; then
		git clone https://github.com/libretro/libretro-super.git
		cd libretro-super
		mv -v build-config.sh build-config.save
		cp -v ~/Documents/build-config.sh .
		cd -
	fi
	cd libretro-super
	git pull

	cd libretro-ppsspp
	time ./b.sh --rpi64 --libretro
	cp -v build/lib/ppsspp_libretro.so /retroarch/cores/
fi
	;;
20)	
ls -lh /retroarch/cores/puae_libretro.so
echo -n "Rebuild PUAE (Amiga) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d libretro-uae ] || git clone https://github.com/libretro/libretro-uae
	cd libretro-uae
	git pull

	time make -j4
	cp -v puae_libretro.so /retroarch/cores/
fi
	;;
21)	
ls -lh /retroarch/cores/same_cdi_libretro.so
echo -n "Rebuild SAME CDi core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d same_cdi ] || git clone https://github.com/libretro/same_cdi
	cd same_cdi
	git pull

	# may need to add #include <cstdint> in src/osd/modules/lib/osdlib.h
	time make -j4 -f Makefile.libretro
	cp -v same_cdi_libretro.so /retroarch/cores/
fi
	;;
22)	
ls -lh /retroarch/cores/snes9x_libretro.so
echo -n "Rebuild SNES (snes9x) core for Pi 4/400? "
read yn

if [ "$yn" = "y" ]; then
	[ -d snes9x ] || git clone https://github.com/libretro/snes9x
	cd snes9x
	git pull

	cd libretro
	make clean
	time make -j4
	cp -v snes9x_libretro.so /retroarch/cores/
	cd - && cd ..
fi
	;;
23)	
[ -d stella ] || git clone https://github.com/stella-emu/stella
cd stella

if git pull ; then
	ls -lh /retroarch/cores/stella_libretro.so
	echo -n "Rebuild Stella (Atari 2600) core? "
	read yn

	if [ "$yn" = "y" ]; then
		./configure --enable-release
		time make -j4
		cd src/os/libretro
		time make -j4
		cp -v stella_libretro.so /retroarch/cores/
	fi
fi
	;;
24)	
ls -lh /retroarch/cores/vice_*_libretro.so
echo -n "Rebuild VICE (Commodore 8-bit) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d vice-libretro ] || git clone https://github.com/libretro/vice-libretro
	cd vice-libretro
	git pull

	for type in x128 x64 x64sc xpet xplus4 xvic; do
		make clean
		make -j4 EMUTYPE=${type}
		cp -v vice_${type}_libretro.so /retroarch/cores/
	done
fi
	;;
25)	
ls -lh /retroarch/cores/px68k_libretro.so
echo -n "Rebuild X68000 (Sharp) core? "
read yn

if [ "$yn" = "y" ]; then
	[ -d px68k-libretro ] || git clone https://github.com/libretro/px68k-libretro
	cd px68k-libretro
	git pull

	make clean
	time make -j4 -f Makefile
	cp -v px68k_libretro.so /retroarch/cores/
fi
	;;
26)	
echo -n "Rebuild relevent cores usable here but from Libretro Super project? "
read yn

if [ "$yn" = "y" ]; then
	if [ ! -d libretro-super ]; then
		git clone https://github.com/libretro/libretro-super.git
		cd libretro-super
		mv -v build-config.sh build-config.save
		cp -v ~/Documents/build-config.sh .
		cd -
	fi
	cd libretro-super
	git pull

	#SHALLOW_CLONE=1 ./libretro-fetch.sh retroarch
	time make

	cd dist/unix
	find . -name '*.so' -exec du -b {} /retroarch/cores/{} \; 2> /dev/null | less
	echo "copy/test any new core made here from $PWD -> /retroarch/cores"
fi
	;;
27)
[ -d vpinball ] || git clone https://github.com/vpinball/vpinball
cd vpinball

if git pull ; then
	ls -lh /VPinballX/VPinballX_BGFX
	echo -n "Rebuild Virtual Pinball X? "
	read yn

	if [ "$yn" = "y" ]; then
		platforms/linux-aarch64/external.sh
		time cmake -DBUILD_RPI=ON -DCMAKE_BUILD_TYPE=Release -B build
		time cmake --build build -- -j$(nproc)
	fi
fi
	;;
*)
	echo "'$core' ???"
	;;
esac

done
