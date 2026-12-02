cmake_minimum_required(VERSION 3.13...4.3)

list(APPEND HIDAPI_PUBLIC_HEADERS "hidapi_winapi.h")

set(SOURCES
    hid.c
    hidapi_cfgmgr32.h
    hidapi_descriptor_reconstruct.c
    hidapi_descriptor_reconstruct.h
    hidapi_hidclass.h
    hidapi_hidpi.h
    hidapi_hidsdi.h
    hidapi_winapi_crt_compat.h
)

if(BUILD_SHARED_LIBS)
    list(APPEND SOURCES hidapi.rc)
    if(HIDAPI_NO_CRT)
        list(APPEND SOURCES hidapi_winapi_dllmain.c)
    endif()
endif()

add_library(hidapi_winapi
    ${HIDAPI_PUBLIC_HEADERS}
    ${SOURCES}
)
hidapi_configure_sanitizers(hidapi_winapi)
if(HIDAPI_BUILD_AS_CXX)
    set_source_files_properties(hid.c hidapi_descriptor_reconstruct.c PROPERTIES LANGUAGE CXX)
endif()
target_link_libraries(hidapi_winapi
    PUBLIC hidapi_include
)

target_compile_definitions(hidapi_winapi
    # CMake compiles hidapi_descriptor_reconstruct.c as a separate translation unit,
    # so hid.c must not #include it (to avoid duplicate symbol LNK4006 in static builds).
    PRIVATE HIDAPI_CMAKE_V0_BUILD
)

if(HIDAPI_NO_CRT)
    target_compile_definitions(hidapi_winapi PRIVATE HIDAPI_NO_CRT)
    target_link_libraries(hidapi_winapi PRIVATE ${HIDAPI_WINAPI_SYSTEM_LIBS})
    if(MSVC)
        include("${CMAKE_CURRENT_LIST_DIR}/no-crt-msvc.cmake")
        hidapi_disable_msvc_runtime_checks(hidapi_winapi)
        # The library does not need __security_cookie from the CRT.
        target_compile_options(hidapi_winapi PRIVATE /GS-)
    endif()
    if(BUILD_SHARED_LIBS)
        if(MSVC)
            target_link_options(hidapi_winapi PRIVATE /NODEFAULTLIB /ENTRY:DllMain)
        elseif(MINGW OR CYGWIN)
            include(CheckSymbolExists)
            check_symbol_exists(__i386__ "" HIDAPI_TARGET_I386)
            if(HIDAPI_TARGET_I386)
                set(dll_entry "_DllMain@12")
            else()
                set(dll_entry DllMain)
            endif()
            target_link_options(hidapi_winapi PRIVATE
                -nostdlib
                -nodefaultlibs
                -Wl,--entry=${dll_entry}
            )
        endif()
    endif()
endif()

if(NOT BUILD_SHARED_LIBS)
    target_compile_definitions(hidapi_winapi
        # prevent marking functions as __declspec(dllexport) for static library build
        # #480: this should be refactored for v1.0
        PUBLIC HID_API_NO_EXPORT_DEFINE
    )
endif()

set_target_properties(hidapi_winapi
    PROPERTIES
        EXPORT_NAME "winapi"
        OUTPUT_NAME "hidapi"
        VERSION ${PROJECT_VERSION}
        PUBLIC_HEADER "${HIDAPI_PUBLIC_HEADERS}"
)

# compatibility with find_package()
add_library(hidapi::winapi ALIAS hidapi_winapi)
# compatibility with raw library link
add_library(hidapi ALIAS hidapi_winapi)

if(HIDAPI_INSTALL_TARGETS)
    install(TARGETS hidapi_winapi EXPORT hidapi
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        PUBLIC_HEADER DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/hidapi"
    )
endif()

set(HIDAPI_WINAPI_PC_LIBS_PRIVATE ${HIDAPI_WINAPI_SYSTEM_LIBS})
list(TRANSFORM HIDAPI_WINAPI_PC_LIBS_PRIVATE PREPEND "-l")
list(JOIN HIDAPI_WINAPI_PC_LIBS_PRIVATE " " HIDAPI_WINAPI_PC_LIBS_PRIVATE)

hidapi_configure_pc("${PROJECT_ROOT}/pc/hidapi-backend-specific.pc.in"
    OUTPUT_NAME "hidapi-winapi"
    LIBRARY_NAME "hidapi"
    BACKEND_TARGET hidapi_winapi
    LIBS_PRIVATE "${HIDAPI_WINAPI_PC_LIBS_PRIVATE}"
    DESCRIPTION "C Library for USB/Bluetooth HID device access from Linux, Mac OS X, FreeBSD, and Windows. This is the WinAPI implementation."
)

if(HIDAPI_WITH_TESTS)
     add_subdirectory(test)
endif()

if(DEFINED HIDAPI_BUILD_PP_DATA_DUMP AND HIDAPI_BUILD_PP_DATA_DUMP)
    add_subdirectory(pp_data_dump)
endif()
