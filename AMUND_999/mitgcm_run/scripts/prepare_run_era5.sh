#!/bin/bash
################################################
# Clean out old results and link input files.
################################################

# Save current directory
ORIG_DIR=$PWD

# Optional argument: path to scripts/ directory.
# Can be useful if this script was called from a different directory.
# If unset, assume we're already in it
SCRIPT_DIR=$1
if [ -z "$SCRIPT_DIR" ]; then
    SCRIPT_DIR=$ORIG_DIR
fi

cd $SCRIPT_DIR

cd ../run

# Copy everything from the input directory
cp ../input_era5/* .

# Link input files stored elsewhere
AMUND_IN=/work/n02/n02/shared/baspog/AMUND_files/
ln -s $AMUND_IN/* .


# Forcing files
ERA5_mean6hr_files=/work/n02/n02/breed/UaMITgcm/Ua_InputData/ERA5/6hrAverages_yearly/
echo 'Creating symbolic links to ERA5 files in: ' $ERA5_mean6hr_files
../scripts/linkERA5annualFiles.sh


# Link executable
ln -s ../build/mitgcmuv .

cd $ORIG_DIR
