ExternalProject_Add(ngtcp2
    DEPENDS
        openssl
    GIT_REPOSITORY https://github.com/ngtcp2/ngtcp2.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--depth=1 --sparse --filter=tree:0"
    GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !tests"
    GIT_SUBMODULES ""
    GIT_TAG main
    GIT_REMOTE_NAME origin
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ${EXEC} ${CMAKE_COMMAND} -H<SOURCE_DIR> -B<BINARY_DIR>
        -G Ninja
        -DCMAKE_BUILD_TYPE=Release
        -DCMAKE_TOOLCHAIN_FILE=${TOOLCHAIN_FILE}
        -DCMAKE_INSTALL_PREFIX=${MINGW_INSTALL_PREFIX}
        -DCMAKE_FIND_ROOT_PATH=${MINGW_INSTALL_PREFIX}
        -DBUILD_SHARED_LIBS=OFF
        -DENABLE_LIB_ONLY=ON
        -DENABLE_STATIC_LIB=ON
        -DENABLE_SHARED_LIB=OFF
        -DBUILD_TESTING=OFF
        "-DCMAKE_C_FLAGS='-lz -lbrotlienc -lbrotlidec -lbrotlicommon -lzstd -lcrypt32'"
        "-DCMAKE_C_STANDARD_LIBRARIES='-lzstd -lbrotlienc -lbrotlidec -lbrotlicommon -lz -lcrypt32 -lws2_32 -lbcrypt -lgdi32 -ladvapi32 -luser32'"
        # Static OpenSSL is built with brotli/zstd/zlib, but ngtcp2's
        # check_symbol_exists(SSL_set_quic_tls_cbs) only links
        # libssl/libcrypto (+ws2_32/bcrypt/crypt32), so the probe
        # false-negatives and configure aborts claiming no QUIC
        # support even though ssl/quic objects are in libssl.a.
        # Preset the probe results for the OpenSSL >= 3.5 backend.
        -DHAVE_SSL_PROVIDE_QUIC_DATA=
        -DHAVE_SSL_SET_QUIC_TLS_CBS=1
    BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${EXEC} ${CMAKE_COMMAND} --install <BINARY_DIR>
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(ngtcp2)
cleanup(ngtcp2 install)
