#!/bin/bash

logFilename="job_setup.log"

exec > >(tee -a "$logFilename") 2>&1

now=$(date)
printf "\n*************************************************************\n"
printf "\nrunJobSetup starts %s\n" "$now"



printf "\n************************** NOTICE! **************************\n"

printf '\n1. Make sure you have selected the correct melt parameters in mitgcm_run/input_era5/data.shelfice. \n\n'

printf '2. Make sure you have checked the following options in config_options.py:\n'
printf '  expt_name, work_dir, budget_code, total_time, spinup_time\n\n'

printf '3. Make sure you have selected the correct options for ERA5 or RCP85 forcing in config_options.py.\n\n'

printf '4. If you need to generate ERA5 files, check the right years will be generated in mitgcm_run/scripts/linkERA5annualFiles.sh.\n'

printf "\n*************************************************************\n"

printf '\n >> Do you want to continue? [y/N]\n'

read input
if [[ $input == "y" || $input == "Y" ]]; then
  printf "Continuing\n" 


  # Give Ua file executable permission
  chmod -R 777 .

  cd mitgcm_run

  # Empty the run directory - but first make sure it exists!
  if [ -d "run" ]; then
    cd run
    rm -rf *
  else
    printf 'Creating run directory\n'
    mkdir run
    cd run
  fi


  printf 'Creating master copies of OBCS files\n'
  AMUND_IN=/work/n02/n02/shared/baspog/AMUND_files/

  OBCS_CORR=( UVEL_BSOSE.OBCS_E UVEL_BSOSE.OBCS_W VVEL_BSOSE.OBCS_N )
  for VAR in "${OBCS_CORR[@]}"; do
      cp $AMUND_IN/${VAR} .
      cp ${VAR} ${VAR}.master
  done    

  cd ../../
  printf 'Running setup_uamit_era5.py\n'
  python setup_uamit_era5.py >> $logFilename 2>&1

  cd mitgcm_run/scripts

  printf 'Compiling MITgcm code\n'
  ./compile_era5.sh

  printf 'Running prepare_run_era5.sh script\n'
  ./prepare_run_era5.sh

  cd ../../

  # printf '>> Submitting job to queue\n <<'
  # sbatch --export=ALL -A n02-MRW011816 ./run_coupler.sh



else
  printf "Exiting\n"
  exit


fi