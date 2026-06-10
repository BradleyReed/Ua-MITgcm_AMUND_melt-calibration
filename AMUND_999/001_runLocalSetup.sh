#!/bin/bash

logFilename="job_001_setup.log"

exec > >(tee -a "$logFilename") 2>&1

now=$(date)
printf "001_runLocalSetup starts %s\n" "$now"


# On local machine:

expt_name=$(echo $PWD | awk -F"cases/" '{print $2}' | awk -F"/" '{print $1}')

if [[ $expt_name == "AMUND_000" ]]; then
  read -p "Enter new experiment name: " expt_name
fi

printf "Experiment name: $expt_name\n"

rootDir="/d/UaMITgcm/cases/AMUND_000/"
localDir="/d/UaMITgcm/cases/$expt_name/"


# Machine for compiling Ua (Ubuntu)
hostname1="MACHINE"
username1="USER"
remote1="$username1@$hostname1"
remote1Dir="/home/USER/Documents/UaMITgcm/cases/$expt_name/"

# Machine for running UaMITgcm
hostname2="login.archer2.ac.uk"
username2="USER"
remote2="$username2@$hostname2"
remote2Dir="/home/n02/n02/USER/work/UaMITgcm/cases/$expt_name/"


# Run local setup


# Run the matlab function GenerateInitialDataForMITFile.m to create: DataForMIT.mat ('B_forMITgcm','b_forMITgcm','mask_forMITgcm')
while true; do
  printf "\n\n"
  read -p "GenerateInitialDataForMITFile (y/[n])? " key
  if [[ $key == "y" ]]; then
    cd ua_custom
    printf "Running GenerateInitialDataForMITFile.m\n"
    "C:\Program Files\MATLAB\R2023b\bin\matlab.exe" -noFigureWindows -nosplash -nodesktop -batch  "run('GenerateInitialDataForMITFile.m')"
    cd ../
    break
  elif [[ $key == "n" ]]; then
    break
  elif [[ $key == "" ]]; then
    break
  else
    printf "Press y or n.\n"
  fi
done



# Run the python script saveBinaryFiles.py to create binary files for MITgcm (bathy_AMUND, draft_AMUND)
while true; do
  printf "\n\n"
  read -p "saveBinaryFiles (y/[n])? " key
  if [[ $key == "y" ]]; then
    printf "Running saveBinaryFiles.py\n"
    python saveBinaryFiles.py

    break
  elif [[ $key == "n" ]]; then
    break
  elif [[ $key == "" ]]; then
    break
  else
    printf "Press y or n.\n"
  fi
done



# Run the matlab function GenerateAmundICs.m to generate initial conditions for sea ice, salt, theta: 
  # iniSIDataForMIT.mat: 'SIarea_BSOSE','SIheff_BSOSE','SIhsnow_BSOSE'
  # iniTSDataForMIT.mat: 'THETA_WOA18','SALT_WOA18'
while true; do
  printf "\n\n"
  read -p "GenerateAmundICs (y/[n])? " key
  if [[ $key == "y" ]]; then
    cd ua_custom
    printf "Running GenerateAmundICs.m\n"
    "C:\Program Files\MATLAB\R2023b\bin\matlab.exe" -noFigureWindows -nosplash -nodesktop -batch  "run('GenerateAmundICs.m')"
    cd ../
    break
  elif [[ $key == "n" ]]; then
    break
  elif [[ $key == "" ]]; then
    break
  else
    printf "Press y or n.\n"
  fi
done





while true; do
  printf "\n\n"
  read -p "Compile Ua (y/[n])? " key
  if [[ $key == "y" ]]; then
    printf '> Copying files temporarily to linux machine for compiling Ua\n'
    rsync -avq $localDir $remote1:$remote1Dir

    printf '> Compiling Ua\n'
    ssh -n "$remote1" "cd '$remote1Dir'; ./compile_ua.sh"

    printf '> Copying Ua executable to local dir\n'
    rsync -avqzP $remote1:$remote1Dir/Ua ua_run/Ua

    break
  elif [[ $key == "n" ]]; then
    break
  elif [[ $key == "" ]]; then
    break
  else
    printf "Press y or n.\n"
  fi
done




while true; do
  printf "\n\n"
  read -p "Check/fix files for hidden characters (dos2unix) (y/[n])? " key
  if [[ $key == "y" ]]; then
    printf "Checking files for hidden characters\n"
    files=$(find .)
    for file in $files; do
      dos2unix -k -q $file
    done
    break
  elif [[ $key == "n" ]]; then
    break
  elif [[ $key == "" ]]; then
    break
  else
    printf "Press y or n.\n"
  fi
done



# while true; do
#   printf "\n\n"
#   read -p "Copy files to Archer2? (y/[n])? " key
#   if [[ $key == "y" ]]; then
    
#     files=$(ls -1)
#     for file in $files; do
#       while true; do
#         read -p "$file (y/[n])? " key
#         if [[ $key == "y" ]]; then
#           printf '> Rsync from local to remote\n'
#           rsync -avqzLP $localDir$file $remote2:$remote2Dir$file
#           break
#         elif [[ $key == "n" ]]; then
#           break
#         elif [[ $key == "" ]]; then
#           break
#         else
#           printf "Press y or n.\n"
#         fi
#       done
#     done
    
#     break
#   elif [[ $key == "n" ]]; then
#     break
#   elif [[ $key == "" ]]; then
#     break
#   else
#     printf "Press y or n.\n"
#   fi
# done


# rsync -avqzLP AMUND_*/ USER@login.archer2.ac.uk:/home/n02/n02/USER/work/UaMITgcm/cases/AMUND_*/