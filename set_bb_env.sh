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
  exit 1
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
unset WLANMOD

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
WS=$(readlink -f $scriptdir/../../..)

# Dynamically generate our bblayers.conf since we effectively can't whitelist
# BBLAYERS (by OE-Core class policy...Bitbake understands it...) to support
# dynamic workspace layer functionality.
python $scriptdir/get_bblayers.py ${WS}/poky \"meta*\" > $scriptdir/bblayers.conf

# Convienence function provided for the QuIC provided OE Linux distro.
build9640() {
  export MACHINE=mdm9640
  cdbitbake mdm-image && \
  cdbitbake mdm-recovery-image
}

buildperf9640() {
  export MACHINE=mdm9640-perf
  cdbitbake mdm-perf-image
}

buildboth9640() {
  build9640
  buildperf9640
}

build9607() {
  export MACHINE=mdm9607
  cdbitbake mdm-image
  cdbitbake mdm-recovery-image
}

buildperf9607() {
  export MACHINE=mdm9607-perf
  cdbitbake mdm-perf-image
}

buildboth9607() {
  build9607
  buildperf9607
}

build-8016-image() {
  export MACHINE=apq8016
  cdbitbake mdm-image
}

build-8016-perf-image() {
  export MACHINE=apq8016-perf
  cdbitbake mdm-perf-image
}

build-both-8016-images() {
  build-8016-image
  build-8016-perf-image
}


build8009() {
  export MACHINE=apq8009 WLANMOD=rome
  cdbitbake mdm-image
  cdbitbake apq8009-persist-image
  cdbitbake mdm-recovery-image
}

build8009rome() {
  export MACHINE=apq8009 WLANMOD=rome
  cdbitbake mdm-image
  cdbitbake apq8009-persist-image
  cdbitbake mdm-recovery-image
}

buildperfcalifornium() {
  export MACHINE=mdmcalifornium-perf
  cdbitbake mdm-perf-image
}
buildcalifornium() {
  export MACHINE=mdmcalifornium
  cdbitbake mdm-image && \
  cdbitbake mdm-recovery-image
}

buildbothcalifornium() {
  buildcalifornium
  buildperfcalifornium
}

buildclean() {
  set -x
  cd ${WS}/poky/build

  rm -rf bitbake.lock pseudodone sstate-cache tmp-glibc/* cache && cd - || cd -
  set +x
}

cdbitbake() {
  local ret=0
  cd ${WS}/poky/build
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
. ${WS}/poky/oe-init-build-env

# Let bitbake use the following env-vars as if they were pre-set bitbake ones.
# (BBLAYERS is explicitly blocked from this within OE-Core itself, though...)
# oe-init-build-env calls oe-buildenv-internal which sets
# BB_ENV_EXTRAWHITE, append our vars to the list
export BB_ENV_EXTRAWHITE="${BB_ENV_EXTRAWHITE} DL_DIR WLANMOD"
