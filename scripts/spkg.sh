#!/bin/sh
# File: /sbin/spkg 0755 root:root
# Copyright (C) 2021-2023 Artjom Slepnjov, Shellgen
# License GPLv3: GNU GPL version 3 only
# http://www.gnu.org/licenses/gpl-3.0.html
# Usage: ABI=${ABI} ROOT_DIR=${ROOT_DIR} PKG_DIR=${PKG_DIR} spkg ${CATEGORY}/${PN}
# Date: 2023-10-10 10:00 UTC - fix: near to compat-posix

IFS="$(printf '\n\t')"; IFS=${IFS%?} RUN='spkg'
EXIT='exit' RUN=${RUN##*/} OLDPWD=${OLDPWD} EXITCODE='0' ERRO=
ABI=${ABI:=x32} ROOT_DIR=${ROOT_DIR:=/} PKG_DIR=${PKG_DIR} X= PKGS= PKG= XROOT_DIR= BINDIR=
ZCOMP='gunzip' DBFILE="${ROOT_DIR%/}/var/db/pkgs.db" NL= FN= CPN= PABI=
ERRO="\e[0;31m +\e[0;36m ${RUN}\e[m... \e[0;31merror\e[m\n"

test -n "${FUNCNAME-}" && EXIT='return'
#trap printf ${PKG_DIR}\n; printf ${FN}: ${ERRO}"' ERR
#trap trap - ERR; cd ${OLDPWD}; unset -f _XERROR' 0

_XERROR(){ printf "spkg \e[0;33m--install\e[0;36m ${FN}\e[m... \e[0;31merror\e[m\n";}

X='u' # update pkg default
test "${RUN#${RUN%-force}}" = '-force' && X='u'
{ test -w "${ROOT_DIR}" && : diskwrite '/' ;} || ${EXIT}

for PKG_DIR in ${PKG_DIR:=/pkg} '/pkg' '/pkg'* '/mnt/root/pkg' '/mnt/'*'/pkg'; do
  test -d "${PKG_DIR%/}" && break
done

for PKG in ${@}; do
  PKGS="${PKGS:+${PKGS}${IFS}}${PKG_DIR}/${PKG}_*[0-9]*_${ABI}.c[glx]z"
  PKGS="${PKGS:+${PKGS}${IFS}}${PKG_DIR}/${PKG}_*[0-9]*_all.c[glx]z"
done

XROOT_DIR=${ROOT_DIR}

case ${ROOT_DIR} in
  '/tmp/'*|*'/chroot/'*);;
  *)
    if test "X${ABI}" != 'Xx32' && test -z "${ABI_BUILD}"; then
      XROOT_DIR="${XROOT_DIR}/tmp/pkgroot"
      XROOT_DIR="/${XROOT_DIR#${XROOT_DIR%%[!/]*}}"  # string clear all `//` and more
      mkdir -pm 0755 "${XROOT_DIR}"
    fi
  ;;
esac

#printf %s\n ROOT_DIR=${XROOT_DIR} PKG_DIR=${PKG_DIR} ABI=${ABI}
cd ${XROOT_DIR} || ${EXIT}

{ test "X${ABI}" != 'Xx32' && test -z "${ABI_BUILD}" ;} &&
case ${ROOT_DIR} in
  '/tmp/'*|*'/chroot/'*);;
  *)
    mkdir -pm 0755 usr ../../opt/sbin ../../lib32 ../../lib64
    mkdir -pm 0755 ../../../usr/i686-pc-linux-gnu ../../../usr/x86-64-pc-linux-gnu

    ln -sf ../../opt/bin .
    ln -sf ../../opt/sbin .
    ln -sf ../../lib .
    ln -sf ../../lib32 .
    ln -sf ../../lib64 .
    ln -sf ../../etc .
    ln -sf ../../opt .
    ln -sf ../../var .

    ln -sf ../../../opt/bin usr/
    ln -sf ../../../opt/sbin usr/
    ln -sf ../../../lib usr/
    ln -sf ../../../lib32 usr/
    ln -sf ../../../lib64 usr/
    ln -sf ../../../usr/i686-pc-linux-gnu usr/
    ln -sf ../../../usr/x86-64-pc-linux-gnu usr/
    ln -sf ../../../usr/include usr/
    ln -sf ../../../usr/libexec usr/
    ln -sf ../../../usr/local usr/
    ln -sf ../../../usr/share usr/
  ;;
esac

#printf %s\\n PKG_DIR=${PKG_DIR}'"
for PKG in ${PKGS}; do
  test -e "${PKG}" || continue
  FN="${PKG#${PKG%/*/*}/}"; CPN=${FN%%_*}; PABI="${PKG#${PKG%_*}_}"; PABI=${PABI%.*}
  P="${ROOT_DIR%/}/etc/postinst.d/${CPN}.env"
  check-pkg "${CPN} ${PABI}" >/dev/null && continue
  case ${PKG} in
    *'.cxz')
      #xz -dc ${PKG} | cpio --quiet -idmD ${ROOT_DIR} 2> /dev/null
      # file exists (newer time): ignore
      ZCOMP='unxz'
    ;;
    *'.clz')
      ZCOMP='lzop'
    ;;
    *'.cgz'|*'.cpio.gz')
      ZCOMP='gunzip'
    ;;
  esac
  ${ZCOMP} -dc ${PKG} | cpio -${X}im 2> /dev/null || { EXITCODE='1'; _XERROR; continue;}
  test -s "${P}" && . ${P} && printf '%s\n' "${P}... ok"
  # no compat: <posix> - for <read> required last string to empty.
  #test -s ${DBFILE}" && NL=${IFS}
  #printf ${NL}${CPN} ${PABI} >> ${DBFILE}
  NL=${IFS}
  printf "${CPN} ${PABI}${NL}" >> ${DBFILE}
  printf "spkg \e[0;33m--install\e[0;31m ${FN}\e[m... \e[0;33mok\e[m\n"
done
test "${EXITCODE}" -eq '0'
