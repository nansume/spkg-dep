#!/bin/sh
# File: /sbin/spkg-iworld 0755 root:root
# Usage: spkg-iworld ${@}
# Description: add pkg install into <world> list.

NL="$(printf '\n\t')"; NL=${NL%?}
PKGS=${@}
ROOT_DIR=${ROOT_DIR:=/}
INSDB="${ROOT_DIR%/}/var/lib/spkg/world"
PABI=${ABI}
WPKG= PKG=

cd ${PKG_DIR:=/pkg} &&

for PKG in ${PKGS}; do
  test -n "${PKG%%#*}" || continue
  { check-pkg "${PKG} ${PABI}" || check-pkg "${PKG} all" ;} >/dev/null && continue
  pkg-is ${PKG} >/dev/null || continue
  while IFS= read -r WPKG; do
    test -n "${WPKG%%#*}" || continue
    if test "x${PKG}" = "x${WPKG}"; then
      continue 2
    fi
  done < ${INSDB}
  printf "${PKG}${NL}" >> ${INSDB}
done
