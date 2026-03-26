#!/bin/sh
# File: /sbin/spkg-xdub 0755 root:root
# Date: 2025-02-13 16:00 UTC - last change
# Usage: PKGS=$(PKGS=${PKGS} spkg-xdub ${@})
# Description: remove a duplicate into <list>.

PKGS=${PKGS}

isnodup() {
  for X in ${2}; do
    test "x${X}" != "x${1}" || return
  done
}

remdup() {
  local X=${1}; local P
  shift
  for P in ${@}; do
    isnodup ${P} "${X}" || return
  done
}

cd ${PKG_DIR:=/pkg} || return

for P in '' ${PKGS}; do
  test -n "${P}" || PKGS=
  remdup ${P} ${@} && PKGS=${PKGS}${PKGS:+ }${P}
done

printf '%s\n' "${PKGS}"