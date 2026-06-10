###### 1. Server workflow options ######

expt_name = 'AMUND_999'  # <<<------------ NAME OF MODEL RUN
use_xmitgcm = True
save_dumps = False
save_tmp_ckpt = False

work_dir = '/work/n02/n02/breed/UaMITgcm/cases/'+expt_name+'/'  # <<<------------ WORKING DIRECTORY
mit_case_dir = work_dir+'mitgcm_run/'
ua_exe_dir = work_dir+'ua_run/'
output_dir = work_dir+'output/'

budget_code = 'n02-????????' # <<<------------ PUT BUDGET CODE HERE


###### 2. Coupling options ######

total_time = 12*115 # <<<------------ HOW LONG TO RUN FOR?
spinup_time = 12*25 # <<<------------ SPIN UP TIME
couple_step = 1 # <<<------------ COUPLING EVERY MONTH

melt_coupling = 'avg'

calendar_type = 'standard' # <<< ERA5 run
# calendar_type = 'noleap' # <<< RCP85 run
output_freq = 'monthly'

digging = 'bathy'
filling = True
adjust_vel = True

preserve_ocean_mask = True  # Necessary for Bear Ridge grounded icebergs

pload_option = 'constant'
pload_temp = 1.
pload_salt = 34.5

ua_ini_restart = True

correct_obcs_online = True
obcs_transient = False # <<< ERA5 run
# obcs_transient = True # <<< RCP85 run
correct_obcs_steps = 12

###### 3. MITgcm parameters ######

coordinates = 'latlon'

use_seaice = True
use_cal_pkg = True

deltaT = 300
hFacMin = 0.1
hFacMinDr = 10.
rhoConst = 1028.5
seaice_nz = 7

startDate = '19850101' # <<< ERA5 run
# startDate = '19950101' # <<< RCP85 run

use_addmass = True
seaice_sigma = False


###### 4. Filenames ######

bathyFile = 'bathy_AMUND' # <<< ERA5 run
draftFile = 'draft_AMUND' # <<< ERA5 run
pload_file = 'pload_AMUND' # <<< ERA5 run
# bathyFile = 'bathy_PAS' # <<< RCP85 run
# draftFile = 'draft_PAS' # <<< RCP85 run
# pload_file = 'pload_PAS' # <<< RCP85 run


ismr_name = 'state2D'
etan_name = 'state2D'
output_names = ['state2D', 'stateExf', 'stateTheta', 'stateSalt', 'stateVel']

obcs_file_w_u = 'UVEL_BSOSE.OBCS_W' # <<< ERA5 run
obcs_file_e_u = 'UVEL_BSOSE.OBCS_E' # <<< ERA5 run
obcs_file_n_v = 'VVEL_BSOSE.OBCS_N' # <<< ERA5 run
# obcs_file_w_u = 'LENS_ens001_UVEL_W_' # <<< RCP85 run
# obcs_file_e_u = 'LENS_ens001_UVEL_E_' # <<< RCP85 run
# obcs_file_n_v = 'LENS_ens001_VVEL_N_' # <<< RCP85 run


ini_temp_file = 'THETA_WOA18.ini'
ini_salt_file = 'SALT_WOA18.ini'

ini_area_file = 'SIarea_BSOSE.ini'
ini_heff_file = 'SIheff_BSOSE.ini'
ini_hsnow_file = 'SIhsnow_BSOSE.ini'