#!/bin/sh
# File: /sbin/pkg-is 0755 root:root
# Usage: ABI=${ABI} pkg-is ${CATEGORY}/${PN}
# Date: 2023-12-07 08:00 UTC - last change

EXIT='exit' IFS="$(printf '\n\t')"; IFS=${IFS%?} EXITCODE='1'

for PKG_DIR in ${PKG_DIR:=/pkg} '/pkg' '/pkg'* '/mnt/root/pkg' '/mnt/'*'/pkg'; do
  test -d "${PKG_DIR%/}" && break
done

cd ${PKG_DIR:?} &&

PKGS=
for PKG in ${@}; do
  PKGS="${PKGS:+${PKGS}${IFS}}${PKG_DIR}/${PKG}_*[0-9]*_${ABI}.c[glx]z"
  PKGS="${PKGS:+${PKGS}${IFS}}${PKG_DIR}/${PKG}_*[0-9]*_all.c[glx]z"
done


for PKG in ${PKGS}; do
  test -e "${PKG}" || continue
  printf %s\\n "${PKG}"
  EXITCODE='0'
  break
done

test "0${EXITCODE}" -eq '0'
