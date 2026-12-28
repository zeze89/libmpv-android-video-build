#!/bin/bash -e
#
# Nightmare TV eklemeleri (2026-08-22): asagidaki configure cagrisina
# yadif, bwdif ve spdif/mpegts/matroska eklendi.
#
# Sebep: stok derlemede HICBIR ayristirici ve HICBIR muxer yok. TR canli
# kanallari 1080i25 geliyor, mpv "Creating filter 'yadif' failed" deyip
# ham taramali kareyi basiyor: tarak disi cikiyor ve hareketin YARISI
# atiliyor. Windows'ta tam donanimli bir libmpv ile olculdu: cikis
# 25 -> 50 fps oldu, tarak disi kayboldu, sahibi dogruladi.
#
# Muxer yoklugu ayrica Ses Passthrough'u (ucretli ozellik) sessizce
# donduruyor ve stream-record'u dosya uretemez birakiyor.
#
# yadif ve bwdif LGPL 2.1+, yani --disable-gpl durusu bozulmuyor.
#
# ALTYAPI FILTRELERI (2026-08-23, Windows tarafinda SAHADA olculdu):
# yadif/bwdif TEK BASINA YETMIYOR. lavfi grafigi bicim donusumu icin scale
# ariyor, bulamayinca grafigi KOMPLE iptal edip ayristiriciyi kapatiyor:
#   ffmpeg: 'scale' filter not present, cannot convert formats
#   lavfi: failed to configure the filter graph
#   vf: Disabling filter userdeint because it has failed
# Donanim kod cozmede (nv12) donusum zorunlu, yani sahada HER kanalda
# tetikleniyor. Windows'ta win-v1 tam bu yuzden hicbir sey degistirmedi;
# ikilide filtre adinin gecmesi kanit degil, grafigin kuruldugunu gormek sart.
#
# LGPL KARSILIKLAR (2026-10-10): select/decimate (tekrar kare ayiklama,
# mpdecimate GPL), deblock (pp/spp ailesi GPL), fieldmatch (ters telesine,
# pullup GPL). Hepsi LGPL 2.1+; uygulamada kendiliginden acilmaz. TV'lerdeki
# gomulu yolda (mediacodec_embed) yazilim filtresi hic calismaz.
#
# MOTOR PAKETI (2026-10-29, sahip onayi, Windows win-v7 ile ayni): astats,
# ebur128, silencedetect, freezedetect, dialoguenhance, speechnorm, bbox ve
# kapali altyazi cozucusu ccaption (codec adi cc_dec; configure adi ccaption).
# cropdetect BILEREK YOK: ffmpeg 6.0 configure'da cropdetect_filter_deps="gpl",
# bu derleme --disable-gpl; siyah kenar olcumu icin LGPL bbox kullanilir.
#

. ../../include/depinfo.sh
. ../../include/path.sh

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf _build$ndk_suffix
	exit 0
else
	exit 255
fi

mkdir -p _build$ndk_suffix
cd _build$ndk_suffix

cpu=armv7-a
[[ "$ndk_triple" == "aarch64"* ]] && cpu=armv8-a
[[ "$ndk_triple" == "x86_64"* ]] && cpu=generic
[[ "$ndk_triple" == "i686"* ]] && cpu="i686 --disable-asm"

cpuflags=
[[ "$ndk_triple" == "arm"* ]] && cpuflags="$cpuflags -mfpu=neon -mcpu=cortex-a8"

../configure \
	--target-os=android --enable-cross-compile --cross-prefix=$ndk_triple- --ar=$AR --cc=$CC --nm=llvm-nm --ranlib=$RANLIB \
	--arch=${ndk_triple%%-*} --cpu=$cpu --pkg-config=pkg-config \
	--extra-cflags="-I$prefix_dir/include $cpuflags" --extra-ldflags="-L$prefix_dir/lib" \
	\
	--disable-gpl \
	--disable-nonfree \
	--enable-version3 \
	--enable-static \
	--disable-shared \
	--disable-vulkan \
	--disable-iconv \
	--disable-stripping \
	--pkg-config-flags=--static \
	\
	--disable-muxers \
	--disable-decoders \
	--disable-encoders \
	--disable-demuxers \
	--disable-parsers \
	--disable-protocols \
	--disable-devices \
	--disable-filters \
	--disable-doc \
	--disable-avdevice \
	--disable-postproc \
	--disable-programs \
	--disable-gray \
	--disable-swscale-alpha \
	\
	--enable-jni \
	--enable-bsfs \
	--enable-mediacodec \
	\
	--disable-dxva2 \
	--disable-vaapi \
	--disable-vdpau \
	--disable-bzlib \
	--disable-linux-perf \
	--disable-videotoolbox \
	--disable-audiotoolbox \
	\
	--enable-small \
	--enable-hwaccels \
	--enable-optimizations \
	--enable-runtime-cpudetect \
	\
	--enable-mbedtls \
	\
	--enable-libdav1d \
	\
	--enable-libxml2 \
	\
	--enable-avutil \
	--enable-avcodec \
	--enable-avfilter \
	--enable-avformat \
	--enable-swscale \
	--enable-swresample \
	\
	--enable-decoder=flv \
	--enable-decoder=h263 \
	--enable-decoder=h263i \
	--enable-decoder=h263p \
	--enable-decoder=h264* \
	--enable-decoder=mpeg1video \
	--enable-decoder=mpeg2* \
	--enable-decoder=mpeg4* \
	--enable-decoder=vp6 \
	--enable-decoder=vp6a \
	--enable-decoder=vp6f \
	--enable-decoder=vp8* \
	--enable-decoder=vp9* \
	--enable-decoder=hevc* \
	--enable-decoder=av1* \
	--enable-decoder=libdav1d \
	--enable-decoder=theora \
	--enable-decoder=msmpeg* \
	--enable-decoder=mjpeg* \
	--enable-decoder=wmv* \
	\
	--enable-decoder=aac* \
	--enable-decoder=ac3 \
	--enable-decoder=alac \
	--enable-decoder=als \
	--enable-decoder=ape \
	--enable-decoder=atrac* \
	--enable-decoder=eac3 \
	--enable-decoder=flac \
	--enable-decoder=gsm* \
	--enable-decoder=mp1* \
	--enable-decoder=mp2* \
	--enable-decoder=mp3* \
	--enable-decoder=mpc* \
	--enable-decoder=opus \
	--enable-decoder=ra* \
	--enable-decoder=ralf \
	--enable-decoder=shorten \
	--enable-decoder=tak \
	--enable-decoder=tta \
	--enable-decoder=vorbis \
	--enable-decoder=wavpack \
	--enable-decoder=wma* \
	--enable-decoder=pcm* \
	--enable-decoder=dsd* \
	--enable-decoder=dca \
	--enable-decoder=truehd \
	--enable-decoder=mlp \
	--enable-decoder=vc1 \
	--enable-decoder=amrnb \
	--enable-decoder=amrwb \
	--enable-decoder=adpcm_ms \
	--enable-decoder=adpcm_ima_wav \
	--enable-decoder=adpcm_ima_qt \
	--enable-decoder=dvvideo \
	\
	--enable-decoder=ssa \
	--enable-decoder=ass \
	--enable-decoder=dvbsub \
	--enable-decoder=dvdsub \
	--enable-decoder=pgssub \
	--enable-decoder=srt \
	--enable-decoder=stl \
	--enable-decoder=subrip \
	--enable-decoder=subviewer \
	--enable-decoder=subviewer1 \
	--enable-decoder=text \
	--enable-decoder=vplayer \
	--enable-decoder=webvtt \
	--enable-decoder=movtext \
	--enable-decoder=ccaption \
	\
	--enable-demuxer=concat \
	--enable-demuxer=data \
	--enable-demuxer=flv \
	--enable-demuxer=hls \
	--enable-demuxer=latm \
	--enable-demuxer=live_flv \
	--enable-demuxer=loas \
	--enable-demuxer=m4v \
	--enable-demuxer=mov \
	--enable-demuxer=mpegps \
	--enable-demuxer=mpegts \
	--enable-demuxer=mpegvideo \
	--enable-demuxer=hevc \
	--enable-demuxer=rtsp \
	--enable-demuxer=mpeg4 \
	--enable-demuxer=mjpeg* \
	--enable-demuxer=avi \
	--enable-demuxer=av1 \
	--enable-demuxer=matroska \
	--enable-demuxer=dash \
	--enable-demuxer=webm_dash_manifest \
	\
	--enable-demuxer=aac \
	--enable-demuxer=ac3 \
	--enable-demuxer=aiff \
	--enable-demuxer=ape \
	--enable-demuxer=asf \
	--enable-demuxer=au \
	--enable-demuxer=avi \
	--enable-demuxer=flac \
	--enable-demuxer=flv \
	--enable-demuxer=matroska \
	--enable-demuxer=mov \
	--enable-demuxer=m4v \
	--enable-demuxer=mp3 \
	--enable-demuxer=mpc* \
	--enable-demuxer=ogg \
	--enable-demuxer=pcm* \
	--enable-demuxer=rm \
	--enable-demuxer=shorten \
	--enable-demuxer=tak \
	--enable-demuxer=tta \
	--enable-demuxer=wav \
	--enable-demuxer=wv \
	--enable-demuxer=xwma \
	--enable-demuxer=dsf \
	--enable-demuxer=truehd \
	--enable-demuxer=dv \
        --enable-demuxer=dts \
        --enable-demuxer=dtshd \
	\
	--enable-demuxer=ass \
	--enable-demuxer=srt \
	--enable-demuxer=stl \
	--enable-demuxer=webvtt \
	--enable-demuxer=subviewer \
	--enable-demuxer=subviewer1 \
	--enable-demuxer=vplayer \
	\
	--enable-parser=h263 \
	--enable-parser=h264 \
	--enable-parser=hevc \
	--enable-parser=mpeg4 \
	--enable-parser=mpeg4video \
	--enable-parser=mpegvideo \
	\
	--enable-parser=aac* \
	--enable-parser=ac3 \
	--enable-parser=cook \
	--enable-parser=dca \
	--enable-parser=flac \
	--enable-parser=gsm \
	--enable-parser=mpegaudio \
	--enable-parser=tak \
	--enable-parser=mlp \
	--enable-parser=vc1 \
	--enable-parser=vorbis \
 	--enable-parser=dca \
	\
	--enable-filter=overlay \
	--enable-filter=equalizer \
	--enable-filter=yadif \
	--enable-filter=bwdif \
	--enable-filter=scale \
	--enable-filter=format \
	--enable-filter=null \
	--enable-filter=copy \
	--enable-filter=setpts \
	--enable-filter=aformat \
	--enable-filter=aresample \
	--enable-filter=anull \
	--enable-filter=asetpts \
	--enable-filter=atadenoise \
	--enable-filter=unsharp \
	--enable-filter=gradfun \
	--enable-filter=select \
	--enable-filter=decimate \
	--enable-filter=deblock \
	--enable-filter=fieldmatch \
	--enable-muxer=spdif \
	--enable-muxer=mpegts \
	--enable-muxer=matroska \
	--enable-filter=dynaudnorm \
	--enable-filter=loudnorm \
	--enable-filter=astats \
	--enable-filter=ebur128 \
	--enable-filter=silencedetect \
	--enable-filter=freezedetect \
	--enable-filter=dialoguenhance \
	--enable-filter=speechnorm \
	--enable-filter=bbox \
	\
	--enable-protocol=async \
	--enable-protocol=cache \
	--enable-protocol=crypto \
	--enable-protocol=data \
	--enable-protocol=ffrtmphttp \
	--enable-protocol=file \
	--enable-protocol=ftp \
	--enable-protocol=hls \
	--enable-protocol=http \
	--enable-protocol=httpproxy \
	--enable-protocol=https \
	--enable-protocol=pipe \
	--enable-protocol=rtmp \
	--enable-protocol=rtmps \
	--enable-protocol=rtmpt \
	--enable-protocol=rtmpts \
	--enable-protocol=rtp \
	--enable-protocol=subfile \
	--enable-protocol=tcp \
	--enable-protocol=tls \
	--enable-protocol=srt \
	\
	--enable-encoder=mjpeg \
	--enable-encoder=ljpeg \
	--enable-encoder=jpegls \
	--enable-encoder=jpeg2000 \
	--enable-encoder=png \
	--enable-encoder=jpegls \
	\
	--enable-network \

make -j$cores
make DESTDIR="$prefix_dir" install

ln -sf "$prefix_dir"/lib/libswresample.so "$native_dir"
ln -sf "$prefix_dir"/lib/libpostproc.so "$native_dir"
ln -sf "$prefix_dir"/lib/libavutil.so "$native_dir"
ln -sf "$prefix_dir"/lib/libavcodec.so "$native_dir"
ln -sf "$prefix_dir"/lib/libavformat.so "$native_dir"
ln -sf "$prefix_dir"/lib/libswscale.so "$native_dir"
ln -sf "$prefix_dir"/lib/libavfilter.so "$native_dir"
ln -sf "$prefix_dir"/lib/libavdevice.so "$native_dir"
