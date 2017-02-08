#!/usr/bin/bash
set -x
# set_bb_env.sh
# Define macros for build targets.
# Generate bblayers.conf from get_bblayers.py.
# Some convenience macros are defined to save some typing.
# Set the build environement
if [[ ! $(readlink $(which sh)) =~ bash ]]
then
  echo ""
  echo "### ERROR: Please Change your /bin/sh symlink to point to bash. ### "
  echo ""
  echo "### sudo ln -sf /bin/bash /bin/sh ### "
  echo ""
  set +x
  return
fi

# The SHELL variable also needs to be set to /bin/bash otherwise the build
# will fail, use chsh to change it to bash.
if [[ ! $SHELL =~ bash ]]
then
  echo ""
  echo "### ERROR: Please Change your shell to bash using chsh. ### "
  echo ""
  echo "### Make sure that the SHELL variable points to /bin/bash ### "
  echo ""
  exit 1
fi

umask 022
unset MACHINE

# OE doesn't want a set-gid directory for its tmpdir
BT="./build/tmp-glibc"
if [ ! -d ${BT} ]
then
  mkdir -m u=rwx,g=rx,g-s,o=  ${BT}
elif [ -g ${BT} ]
then
  chmod -R g-s ${BT}
fi
unset BT

# Find where the global conf directory is...
scriptdir="$(dirname "${BASH_SOURCE}")"
# Find where the workspace is...
WS=$(readlink -f $scriptdir/../..)
export WORKSPACE=${WS}/..
echo "WORKSPACE=$WORKSPACE"

# Convienence function provided for the QuIC provided OE Linux distro.


unset_bb_env() {
  unset DISTRO MACHINE PRODUCT VARIANT
}

build-8x96auto-image() {
  unset_bb_env
  export MACHINE="8x96auto"
  export DISTRO=auto
  cdbitbake automotive-image
  cdbitbake machine-recovery-image
}


build-8x96auto-perf-image() {
  unset_bb_env
  export MACHINE="8x96auto"
  export DISTRO=auto
  cdbitbake automotive-image
}
build-all-8x96auto-images() {
build-8x96auto-image
build-8x96auto-perf-image
}

build-8x96autofusion-image() {
  export MACHINE="8x96autofusion"
  export DISTRO="poky-agl"
  cdbitbake automotive-image
  cdbitbake machine-recovery-image
}

build_8x96autogvmqin-image() {
  export MACHINE="8x96auto"
  export DISTRO=auto
  cdbitbake automotive-image
}
build_8x96autogvmred-image() {
  export MACHINE="8x96auto"
  export DISTRO=auto
  cdbitbake automotive-image
}
build_8x96autohyp-image() {
build_8x96autogvmqin-image
build_8x96autogvmred-image
}


buildclean() {
  set -x
  cd ${WS}/build

  rm -rf bitbake.lock sstate-cache tmp-glibc cache && cd - || cd -
  set +x
}

cdbitbake() {
  local ret=0
  cd ${WS}/build
  bitbake $@ && cd - || ret=$? && cd -
  return $ret
}

rebake() {
  cdbitbake -c cleanall $@ && \
  cdbitbake $@
}

# Yocto/OE-core works a bit differently than OE-classic so we're
# going to source the OE build environment setup script they provided.
# This will dump the user in ${WS}/yocto/build, ready to run the 
# convienence function or straight up bitbake commands.
. ${WS}/oe-init-build-env

   if [ -z "`grep "meta-ivi-common" ${WS}/build/conf/bblayers.conf`" ]; then
       for layer in meta-agl/meta-ivi-common meta-agl/meta-agl meta-agl/meta-agl-bsp meta-openembedded/meta-oe meta-openembedded/meta-multimedia meta-openembedded/meta-ruby meta-openembedded/meta-efl meta-openembedded/meta-networking meta-openembedded/meta-python meta-agl-demo meta-qt5 meta-qti-bsp meta-qti-bsp-noship meta-qti-bsp-prop meta-qti-internal meta-agl/meta-agl-security meta-amb meta-rust meta-security-isafw meta-ivi/meta-ivi meta-genivi-demo/meta-genivi-demo meta-intel-iot-security/meta-security-smack;
          do
             if [ -d ${WS}/$layer ]; then
                echo "BBLAYERS += \"$(readlink -f ${WS}/)/$layer\"" >> ${WS}/build/conf/bblayers.conf;
             fi
          done;
          cat ${WS}/build/conf/agl_bbmask.conf >> ${WS}/build/conf/bblayers.conf;
   fi

# Let bitbake use the following env-vars as if they were pre-set bitbake ones.
# (BBLAYERS is explicitly blocked from this within OE-Core itself, though...)
# oe-init-build-env calls oe-buildenv-internal which sets
# BB_ENV_EXTRAWHITE, append our vars to the list
export BB_ENV_EXTRAWHITE="WORKSPACE ${BB_ENV_EXTRAWHITE} DL_DIR VARIANT"
set +x
