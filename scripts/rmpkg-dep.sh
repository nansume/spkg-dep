#!/bin/sh
# File: /sbin/rmpkg-dep 0755 root:root
# Usage: rmpkg-dep -n <pkg-list>

EXIT='exit' RUN=${0##*/} OLDPWD=${OLDPWD} PKGS=
ERRO="\e[;31m +\e[0;36m ${RUN}\e[m... \e[0;31merror\e[m\n"

test -n "${FUNCNAME-}" && EXIT='return'

# is dry-run (to simulate).
case ${1} in
  '-n') OPTS=${OPTS}${OPTS:+ }${1}; shift;;
esac

cd ${PKG_DIR:=/pkg} || ${EXIT}

set -- "$(spkg-list ${@})"  # remove a duplicate into <list>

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
PKGS=$(PKGS=${PKGS} spkg-xdub ${@})  # if in <list> and <deps-list> is, then del a dup in <deps-list>.
PKGS=$(PKGS=${PKGS} rmpkg-list ${@})  # use deps other <pkgs> remove of <deps-list>
PKGS=$(spkg-isworld ${PKGS})  # filter (remove) pkg of world set
PKGS=${@}${PKGS:+ }${PKGS}

cd ${ROOT_DIR:=/} &&

case ${OPTS} in
  '-n')
    # dry-run (to simulate).
    printf '%s\n' "rmpkg '${PKGS}'";;
  '-h'|'--help')
    printf '%s\n' "${0} -n <package1> <package2> ...";;
  *)
    rmpkg-oworld ${@}
    rmpkg ${PKGS};;
esac
