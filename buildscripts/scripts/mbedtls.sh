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

make CFLAGS=-fPIC CXXFLAGS=-fPIC -j$cores no_test
make CFLAGS=-fPIC CXXFLAGS=-fPIC DESTDIR="$prefix_dir" install
