add_executable(aoelobbytest
    aoelobbytest.cpp
    )

target_include_directories(aoelobbytest
    PUBLIC
    ${CMAKE_SOURCE_DIR}
    ${CMAKE_SOURCE_DIR}/libs
    )

target_link_directories(aoelobbytest
    PUBLIC
    ${DIRECT_PLAY_LIB_DIR}
    )

target_link_libraries(aoelobbytest
    jdplay
    Qt5::Core
    ${DIRECT_PLAY_LIBS}
    ole32
    oleaut32
    )

install(TARGETS aoelobbytest)
