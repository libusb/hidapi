# Runtime checks require CRT startup and support functions.
macro(hidapi_disable_msvc_runtime_checks target)
    set_property(TARGET ${target} PROPERTY MSVC_RUNTIME_CHECKS "")
    # Before CMP0184 NEW, CMake adds /RTC1 directly to the Debug flags.
    foreach(lang C CXX)
        string(REGEX REPLACE "(^| )[-/]RTC1( |$)" " " CMAKE_${lang}_FLAGS_DEBUG "${CMAKE_${lang}_FLAGS_DEBUG}")
    endforeach()
endmacro()
