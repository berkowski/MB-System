#!/usr/bin/env bash
#
# Bash script to install MB-System dependencies on linux systems
# Inspired by GMT's gmt/ci/install-dependencies-linux.sh
#
# Environmental variables that can control the installation:
#

# Install micromamba for packages
Invoke-Expression ((Invoke-WebRequest -Uri https://micro.mamba.pm/install.ps1 -UseBasicParsing).Content)
C:\Users\runneradmin\AppData\Local\micromamba\micromamba.exe shell init -s powershell

# Install dependencies
micromamba create -n ${MAMBA_ENV} \
		   gmt \
           libgdal \
           proj \
           libnetcdf \
           fftw \
           glib
