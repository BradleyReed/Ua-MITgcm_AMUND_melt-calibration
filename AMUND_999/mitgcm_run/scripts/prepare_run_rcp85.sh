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
cp ../input_rcp85/* .

# Link input files stored elsewhere
PAS_IN=/work/n02/n02/shared/baspog/PAS_files/
ln -s $PAS_IN/* .

LENS_WND=/work/n02/n02/shared/baspog/CESM/LENS
LENS_OBCS=/work/n02/n02/shared/baspog/CESM/PAS_obcs/LENS_obcs

echo 'Creating symbolic links to CESM files'
for YEAR in {1994..2100}; do
    ln -s $LENS_WND/*ens001*$YEAR .
    ln -s $LENS_OBCS/*ens001*$YEAR .
done


# Deep copy of some files that will be modified
OBCS_CORR=( UVEL_E UVEL_W VVEL_N )
for VAR in "${OBCS_CORR[@]}"; do
    rm -f LENS_ens001_${VAR}_*
    for YEAR in {1994..2100}; do
        cp $LENS_OBCS/LENS_ens001_${VAR}_$YEAR .
    done
    for f in LENS_ens001_${VAR}_*; do
        cp $f $f.master
    done
done


# Link executable
ln -s ../build/mitgcmuv .

cd $ORIG_DIR