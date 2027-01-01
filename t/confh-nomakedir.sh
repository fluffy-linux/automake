#! /bin/sh
# Copyright (C) 2026-2027 Free Software Foundation, Inc.
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3, or (at your option)
# any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# A config header in a directory without its own Makefile is rebuilt
# by the top-level Makefile, so "make" there must bring it up to date
# before recursing.

. test-init.sh

cat >> configure.ac << 'END'
AC_CONFIG_HEADERS([common/config.h])
AC_CONFIG_FILES([src/Makefile])
AC_OUTPUT
END

mkdir common src
echo 'SUBDIRS = src' > Makefile.am
: > src/Makefile.am

$ACLOCAL
$AUTOCONF
$AUTOHEADER
$AUTOMAKE

$EGREP '^all-am:.* common/config\.h' Makefile.in
$EGREP '^all:.* common/config\.h' Makefile.in
grep '^all.*config\.h' src/Makefile.in && exit 1

./configure
$MAKE
grep NEW_FEATURE common/config.h && exit 1

$sleep
sed '/^AC_OUTPUT/d' configure.ac > t
cat >> t << 'END'
AC_DEFINE([NEW_FEATURE], [1], [New feature.])
AC_OUTPUT
END
mv -f t configure.ac

$MAKE
grep NEW_FEATURE common/config.h.in
grep 'define NEW_FEATURE 1' common/config.h

:
