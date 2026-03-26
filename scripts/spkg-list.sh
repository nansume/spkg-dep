#!/bin/sh
# File: /sbin/spkg-list 0755 root:root
# Copyright (C) 2022-2025 Artjom Slepnjov, Shellgen
# License GPLv3: GNU GPL version 3 only
# http://www.gnu.org/licenses/gpl-3.0.html
# Date: 2025-02-13 16:00 UTC - last change
# Usage: PKGS=$(spkg-list ${PKGS})
# Description: remove a duplicate into <list>.


PKGS=

isnodup() {
  for X in ${2}; do
    test "x${X}" != "x${1}" || return
  done
}

cd ${PKG_DIR:=/pkg} &&

for P in ${@}; do
  isnodup ${P} "${PKGS}" && PKGS="${PKGS:+${PKGS} }${P}"
done

printf '%s\n' "${PKGS}"