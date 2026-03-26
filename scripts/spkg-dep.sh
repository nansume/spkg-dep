#!/bin/sh
# File: /sbin/spkg-dep 0755 root:root
# Copyright (C) 2022-2025 Artjom Slepnjov, Shellgen
# License GPLv3: GNU GPL version 3 only
# http://www.gnu.org/licenses/gpl-3.0.html
# Usage: spkg-dep <pkg-list>


EXIT='exit' RUN=${0##*/} OLDPWD=${OLDPWD} PKGS=
ERRO="\e[;31m +\e[0;36m ${RUN}\e[m... \e[0;31merror\e[m\n"

test -n "${FUNCNAME-}" && EXIT='return'

cd ${PKG_DIR:=/pkg} &&

for PKG in ${@}; do
  test -n "${PKG%%#*}" || continue
  #PKGS=${PKGS:+${PKGS} }${PKG}
  F="/etc/pkg.d/${PKG}.deps"
  test -s "${F}" &&
  while IFS= read -r PKG; do
    PKG=${PKG%%#*}
    test -n "${PKG}" && PKGS="${PKGS:+${PKGS} }${PKG}"
  done < ${F}
done || true

PKGS=$(spkg-list ${PKGS})  # remove a duplicate into <deps-list>
set -- $(spkg-list ${@})   # remove a duplicate into <world-list>
PKGS=$(PKGS=${PKGS} spkg-xdub ${@})  # if in <list> and <deps-list> is, then del a dup in <deps-list>.
PKGS=${@}${PKGS:+ }${PKGS}

spkg-iworld ${@}

cd ${ROOT_DIR:=/} &&
spkg ${PKGS}