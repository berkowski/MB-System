#!/usr/bin/env bash
#
# Bash script to install MB-System dependencies on linux systems
# Inspired by GMT's gmt/ci/install-dependencies-linux.sh
#
# Environmental variables that can control the installation:
#

set -x -e

OS_RELEASE_PATHS=( /etc/os-release /usr/lib/os-release )
FOUND_OS_RELEASE=false
for FILE in "${OS_RELEASE_PATHS[@]}"
do
	if [ -f $FILE ]; then
		echo "Using $FILE for linux distribution information"
		. $FILE
		FOUND_OS_RELEASE=true
		break
	fi
done

if [ "$FOUND_OS_RELEASE" != true ]; then
	echo "warning: no os-release file found in paths: ${OS_RELEASE_PATHS[@]}"
fi

# Check for ID and VERSION_ID.  Error out if either are missing
if [ -z "${ID+set}" ]; then
	echo "error: 'ID' parameter is unset"
	exit 1
else
	echo "ID: ${ID}"
fi

if [ -z "${VERSION_ID+set}" ]; then
	echo "error: 'VERSION_ID' parameter is unset"
	exit 1
else
	echo "VERSION_ID: ${VERSION_ID}"
fi

case ${ID} in
	# No distinction between ubuntu and debian at the moment
	ubuntu | debian)
		PACKAGES=(build-essential \
			      libtirpc-dev \
				  netcdf-bin \
				  libnetcdf-dev \
				  libgdal-dev \
				  gmt \
				  libgmt6 \
				  libgmt-dev \
				  libproj-dev \
				  libfftw3-bin \
				  libfftw3-dev \
				  libmotif-dev \
				  xfonts-100dpi \
				  xfonts-75dpi \
				  xfonts-base \
				  libglu1-mesa-dev \
				  libopencv-dev \
				  cmake \
				  gfortran \
				  qt6-base-dev \
				  ccache \
		)
		# ubuntu 22.04 needs python3 and the Qt OpenGL modules installed
		if [[ "$ID" -eq "ubuntu" ]] && (( ${VERSION_ID:0:2} < "24" )) ; then
			PACKAGES+=(python3)
			PACKAGES+=(libqt6opengl6-dev)
		fi
		
		apt-get update
		DEBIAN_FRONTEND="noninteractive" apt-get install -y --no-install-recommends --no-install-suggests ${PACKAGES[@]}
		;;
	fedora)
		PACKAGES=(@c-development \
				  cmake \
				  gdal-devel \
				  gmt-devel \
				  libX11-devel \
				  netcdf-devel \
				  motif-devel \
				  libtirpc-devel \
				  proj-devel \
				  fftw-devel \
				  mesa-libGL-devel \
				  mesa-libGLU-devel \
				  opencv-devel \
				  glib-devel \
				  xorg-x11-fonts-misc \
				  xorg-x11-fonts-75dpi \
				  qt6-qtbase-devel \
				  vtk-devel \
				  ccache
		)
		dnf install -y --disablerepo=fedora-cisco-openh264 ${PACKAGES[@]}
		;;
	*)
		echo "error: unsupported value for parameter ID: ${ID}"
		exit 1
		;;
esac
