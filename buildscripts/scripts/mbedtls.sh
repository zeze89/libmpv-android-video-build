#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	make clean
	exit 0
else
	exit 255
fi

$0 clean # separate building not supported, always clean

# TLS 1.3 stays off, as in 3.4. Connections run on several threads, so the
# library's own locks are on.
python3 scripts/config.py unset MBEDTLS_SSL_PROTO_TLS1_3
python3 scripts/config.py set MBEDTLS_THREADING_C
python3 scripts/config.py set MBEDTLS_THREADING_PTHREAD

# Library only: the sample programs ask for -lpthread, which bionic lacks.
make CFLAGS=-fPIC CXXFLAGS=-fPIC -j$cores lib
mkdir -p "$prefix_dir/include" "$prefix_dir/lib"
cp -rp include/mbedtls include/psa "$prefix_dir/include"
cp -p library/libmbedtls.a library/libmbedx509.a library/libmbedcrypto.a "$prefix_dir/lib"
