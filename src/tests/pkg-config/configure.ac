AC_PREREQ([2.69])
AC_INIT([hidapi-pkg-config-test], [1.0])
AC_CONFIG_SRCDIR([test.c])
AM_INIT_AUTOMAKE([foreign])

AC_PROG_CC
PKG_PROG_PKG_CONFIG
AC_ARG_VAR([HIDAPI_PC_MODULE], [pkg-config module to test (default: hidapi)])
: "${HIDAPI_PC_MODULE:=hidapi}"
PKG_CHECK_MODULES([HIDAPI], [$HIDAPI_PC_MODULE])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
