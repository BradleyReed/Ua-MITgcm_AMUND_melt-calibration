# Úa-MITgcm_AMUND_melt-calibration
Amundsen Sea Úa-MITgcm model configuration 

## Running the model

### 1. Local copies
	
After downloading the repository to your compile machine, make a duplicate copy of the example folder and rename appropriately, e.g.

`cp -r <Compile-Machine>:<path_to_UaMITgcm>:<UaMITgcm_repository>/example/AMUND_999 <Compile-Machine>:<path_to_UaMITgcm>/cases/AMUND_001`


So the new copy on the Compile-machine is called AMUND_001


### 2. Specify user variables

Set some variables specific to the user filesystem (all within the AMUND_001 directory):

compile_ua.sh: MATLAB_PATH, REPO_DIR, UA_BUILD, UA_CASE_UPDATES, UA_SOURCE  
mitgcm_run/scripts/case_setup: MITGCM_ROOTDIR  
run_coupler.sh: REPO_DIR, MIT_SOURCE  
run_ua.sh: MCR  
config_options.py: expt_name, work_dir, budget_code  
ua_run/options_for_ua: line 1 and 2 (Experiment name and output directory)  


### 3. Set up Úa variables and MITgcm files

The next step is to generate variables and input files needed for MITgcm for the user-specific geometry. In the following script, USER and MACHINE need to be replaced with user details.

001_runLocalSetup.sh

For this script to run completely, the user will need the following files to be stored inside the ua_custom/ directory: 

- Files supplied by user: Ua_restartfile.mat, GriddedInterpolants_geometry.mat, GriddedInterpolants_smb.mat, FixedBoundaryPoints_AMUND.mat, FixedBoundaryPoints_AMUND.mat
- Files downloaded from the BAS shared directory (/work/n02/n02/shared/baspog/AMUND_files/): delY_AMUND, SI*.ini, SALT*.ini, THETA*.ini


Once the above files are available, the bash script can be run (`./001_runLocalSetup.sh`), and the following options/functions can be selected by the user:

  - GenerateInitialDataForMITFile.m
    - Inputs: delY_AMUND, Ua restart file, Ua boundary coordinates, geometry interpolant, surface mass balance interpolant, slipperiness and rate factor file (If this isn't the restart file)
    - Outputs: MITgridFileAMUND.mat, RefinedMesh_for_MITmask..mat, DataForMIT.mat

  - saveBinaryFiles.py
    - Inputs: delY_AMUND, DataForMIT.mat
    - Outputs: bathy_AMUND, draft_AMUND

  - GenerateAmundICs.m
    - Inputs: MITgridFileAMUND.mat, *.ini files,  DataForMIT.mat, bathy_AMUND, draft_AMUND
    - Outputs: iniTSDataForMIT.mat, iniSIDataForMIT.mat

  - Compile Úa
    - On a linux machine

  - Check/fix files for hidden characters (dos2unix)



### 4. Copy to Run-machine

Once the above options have been run, the whole directory, including the compiled Úa file, needs to be copied to the Run-Machine (Archer2):

`rsync -avqzLP AMUND_001/ USER@login.archer2.ac.uk:/home/n02/n02/USER/work/UaMITgcm/cases/AMUND_001/`


Move the Úa restart file into ua_run directory (whatever the restart file is called, and wherever it is located), e.g.,:

`cp ua_custom/AMUND_999-RestartFile.mat ua_run/AMUND_001-RestartFile.mat`  

(note this will get overwritten during simulations.)



### 5. Set up MITgcm

Go to Run-Machine. Before running 002_runArcherSetup_XX.sh (where XX is era5 or rcp85):

1. Make sure you have selected the correct melt parameters in mitgcm_run/input_era5/data.shelfice.
2. Make sure you have checked the following options in config_options.py:
  expt_name, work_dir, budget_code, total_time, spinup_time
3. Make sure you have selected the correct options for ERA5 or RCP85 forcing in config_options.py.
4. If you need to generate ERA5 files, check the right years will be generated in mitgcm_run/scripts/linkERA5annualFiles.sh.

Then run the appropriate job setup script.

`./002_runArcherSetup_XX.sh`

(Compiling MITgcm might take a while)


### 6. Run the model

`sbatch --export=ALL -A n02-xxxxxx ./run_coupler.sh`  

where xxxxxx is your unique budget code.
