SOURCE_DIR=$(dirname $(realpath $0))

MXE_PATH=/usr/lib/mxe
MXE_PREFIX=i686-w64-mingw32.shared
export PATH=$MXE_PATH/usr/bin:$PATH

# cryptopp is linked statically (archive from the .static MXE prefix) so we don't ship
# a standalone cryptopp.dll — an unsigned crypto DLL is a magnet for AV false positives
# (McAfee has quarantined it for some users, breaking gpgnet4ta/replayer/talauncher).
# Headers still come from the shared prefix (same cryptopp version); pointing
# CRYPTOPP_INCLUDE_DIRS at the .static prefix would drag its whole MinGW header tree
# onto the include path.
CRYPTOPP_PREFIX=i686-w64-mingw32.static
apt-get install -y mxe-$MXE_PREFIX-cryptopp mxe-$CRYPTOPP_PREFIX-cryptopp

# The TAF uid public key is optional; without it CMake uses its example key.
UID_PUBKEY_ARG=
if [ -f "${SOURCE_DIR}/faf_pub.pem" ]; then
    UID_PUBKEY_ARG="-DUID_PUBKEY_MODULUS=$(openssl rsa -noout -inform PEM -in ${SOURCE_DIR}/faf_pub.pem -pubin -modulus)"
fi

$MXE_PREFIX-cmake \
    -DENABLE_IRC=OFF \
    -DCMAKE_INSTALL_PREFIX=$(pwd) \
    -DCMAKE_CXX_FLAGS=-s \
    -DCRYPTOPP_LIBRARIES=$MXE_PATH/usr/$CRYPTOPP_PREFIX/lib/libcryptopp.a \
    -DCRYPTOPP_INCLUDE_DIRS= \
    ${UID_PUBKEY_ARG:+"$UID_PUBKEY_ARG"} \
    $SOURCE_DIR || exit
make && make install || exit

cp $SOURCE_DIR/scripts/*.bat bin/

for exe in bin/*.exe; do
    $MXE_PATH/tools/copydlldeps.sh \
        --infile ${exe} \
        --destdir bin \
        --recursivesrcdir $MXE_PATH/usr/$MXE_PREFIX/ \
        --srcdir $SOURCE_DIR/ \
        --copy \
        --enforcedir $MXE_PATH/usr/$MXE_PREFIX/qt5/plugins/platforms/ \
        --objdump $MXE_PATH/usr/bin/$MXE_PREFIX-objdump || exit
done

