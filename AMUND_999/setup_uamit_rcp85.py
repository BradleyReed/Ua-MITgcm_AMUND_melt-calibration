
# Create the initial topography, initial conditions,
# and boundary conditions for MITgcm.
######################################################

import numpy as np
from scipy.io import loadmat
import sys
# Get mitgcm_python in the path
sys.path.append('../../uamitgcm_archer2/tools/')
sys.path.append('../../uamitgcm_archer2/coupling/')
sys.path.append('../../uamitgcm_archer2/MITgcm_67s/utils/python/MITgcmutils/')
from mitgcm_python.file_io import write_binary
from mitgcm_python.utils import calc_hfac
from mitgcm_python.make_domain import do_digging, do_zapping, add_bear_ridge_bergs
from mitgcm_python.ics_obcs import calc_load_anomaly
from set_parameters import Options

# Global parameters
# These are all things set in the input/data namelist.
nx = 600    # first part of delX
dx = 0.1   # second part of delX
ny = 384    # first part of delY
nz = 50     # first part of delZ
dz = [10.0, 10.0, 10.0, 10.0, 12.0, 14.5, 17.5, 21.0, 25.0, 30.0,
            35.0, 40.0, 45.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0,
            50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 60.0,
          70.0, 80.0, 90.0,105.0,125.0,150.0,175.0,200.0,225.0,250.0,
        300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0]   # second part of delZ
dy = [0.0248,0.0248,0.0249,0.0249,0.0250,0.0250,0.0250,0.0251,
      0.0251,0.0252,0.0252,0.0252,0.0253,0.0253,0.0254,0.0254,
      0.0255,0.0255,0.0255,0.0256,0.0256,0.0257,0.0257,0.0258,
      0.0258,0.0259,0.0259,0.0259,0.0260,0.0260,0.0261,0.0261,
      0.0262,0.0262,0.0262,0.0263,0.0263,0.0264,0.0264,0.0265,
      0.0265,0.0266,0.0266,0.0266,0.0267,0.0267,0.0268,0.0268,
      0.0269,0.0269,0.0270,0.0270,0.0271,0.0271,0.0271,0.0272,
      0.0272,0.0273,0.0273,0.0274,0.0274,0.0275,0.0275,0.0276,
      0.0276,0.0276,0.0277,0.0277,0.0278,0.0278,0.0279,0.0279,
      0.0280,0.0280,0.0281,0.0281,0.0282,0.0282,0.0283,0.0283,
      0.0284,0.0284,0.0284,0.0285,0.0285,0.0286,0.0286,0.0287,
      0.0287,0.0288,0.0288,0.0289,0.0289,0.0290,0.0290,0.0291,
      0.0291,0.0292,0.0292,0.0293,0.0293,0.0294,0.0294,0.0295,
      0.0295,0.0296,0.0296,0.0297,0.0297,0.0298,0.0298,0.0299,
      0.0299,0.0300,0.0300,0.0301,0.0301,0.0302,0.0302,0.0303,
      0.0303,0.0304,0.0304,0.0305,0.0305,0.0306,0.0306,0.0307,
      0.0307,0.0308,0.0308,0.0309,0.0309,0.0310,0.0310,0.0311,
      0.0311,0.0312,0.0312,0.0313,0.0313,0.0314,0.0314,0.0315,
      0.0315,0.0316,0.0316,0.0317,0.0317,0.0318,0.0319,0.0319,
      0.0320,0.0320,0.0321,0.0321,0.0322,0.0322,0.0323,0.0323,
      0.0324,0.0324,0.0325,0.0325,0.0326,0.0327,0.0327,0.0328,
      0.0328,0.0329,0.0329,0.0330,0.0330,0.0331,0.0331,0.0332,
      0.0332,0.0333,0.0334,0.0334,0.0335,0.0335,0.0336,0.0336,
      0.0337,0.0337,0.0338,0.0339,0.0339,0.0340,0.0340,0.0341,
      0.0341,0.0342,0.0342,0.0343,0.0344,0.0344,0.0345,0.0345,
      0.0346,0.0346,0.0347,0.0348,0.0348,0.0349,0.0349,0.0350,
      0.0350,0.0351,0.0352,0.0352,0.0353,0.0353,0.0354,0.0354,
      0.0355,0.0356,0.0356,0.0357,0.0357,0.0358,0.0358,0.0359,
      0.0360,0.0360,0.0361,0.0361,0.0362,0.0363,0.0363,0.0364,
      0.0364,0.0365,0.0366,0.0366,0.0367,0.0367,0.0368,0.0369,
      0.0369,0.0370,0.0370,0.0371,0.0372,0.0372,0.0373,0.0373,
      0.0374,0.0375,0.0375,0.0376,0.0376,0.0377,0.0378,0.0378,
      0.0379,0.0379,0.0380,0.0381,0.0381,0.0382,0.0382,0.0383,
      0.0384,0.0384,0.0385,0.0386,0.0386,0.0387,0.0387,0.0388,
      0.0389,0.0389,0.0390,0.0391,0.0391,0.0392,0.0392,0.0393,
      0.0394,0.0394,0.0395,0.0396,0.0396,0.0397,0.0398,0.0398,
      0.0399,0.0399,0.0400,0.0401,0.0401,0.0402,0.0403,0.0403,
      0.0404,0.0405,0.0405,0.0406,0.0406,0.0407,0.0408,0.0408,
      0.0409,0.0410,0.0410,0.0411,0.0412,0.0412,0.0413,0.0414,
      0.0414,0.0415,0.0416,0.0416,0.0417,0.0418,0.0418,0.0419,
      0.0420,0.0420,0.0421,0.0422,0.0422,0.0423,0.0424,0.0424,
      0.0425,0.0426,0.0426,0.0427,0.0428,0.0428,0.0429,0.0430,
      0.0430,0.0431,0.0432,0.0432,0.0433,0.0434,0.0434,0.0435,
      0.0436,0.0436,0.0437,0.0438,0.0439,0.0439,0.0440,0.0441,
      0.0441,0.0442,0.0443,0.0443,0.0444,0.0445,0.0445,0.0446,
      0.0447,0.0448,0.0448,0.0449,0.0450,0.0450,0.0451,0.0452,
      0.0452,0.0453,0.0454,0.0455,0.0455,0.0456,0.0457,0.0457,
      0.0458,0.0459,0.0460,0.0460,0.0461,0.0462,0.0462,0.0463]
dz = np.array(dz)
dy = np.array(dy)

# read information about startDates, spinup time and simulation time from the options
options = Options()

# BasicGrid object to hold some information about the grid - just the variables we need to create all the initial conditions, with the same conventions as the mitgcm_python Grid object where needed. This way we can call calc_load_anomaly without needing a full Grid object.
class BasicGrid:

    def __init__ (self):
        # Build vertical grid
        self.dz = dz
        self.z_edges = -np.cumsum(self.dz)
        self.z_edges = np.insert(self.z_edges,0,0)
        self.z = 0.5*(self.z_edges[:-1] + self.z_edges[1:])

        # Build horizontal grid
        self.lon_1d = np.arange(-140+0.5*dx,-80-0.5*dx+dx,dx);

        dySpacing = dy
        csdySpacing = np.cumsum(dySpacing);

        self.lat_1d =-75.65+(np.insert(csdySpacing,0,0))
        self.lat_1d = 0.5*(self.lat_1d[0:-1]+self.lat_1d[1:])
        
        # Save grid dimensions
        self.nx = nx
        self.ny = ny
        self.nz = nz

    # Calculate hFacC given the bathymetry and ice shelf draft.
    # Save to the object.
    def save_hfac (self, bathy, draft):
        self.hfac = calc_hfac(bathy, draft, self.z_edges, hFacMin=options.hFacMin, hFacMinDr=options.hFacMinDr)

    # Compatibility function with Grid.
    def get_hfac (self, gtype='t'):
        if gtype != 't':
            print('Error (BasicGrid.get_hfac): hfac only exists on tracer grid')
            sys.exit()
        return self.hfac
    
# end BasicGrid object

# Calculate the topography and write to binary files.
def make_topo (grid, ua_topo_file, bathy_file, draft_file, prec=64, dig_option='none'):

    # Read bathymetry and initial ice shelf draft from Ua
    f = loadmat(ua_topo_file)
    bathy = np.transpose(f['B_forMITgcm'])
    draft = np.transpose(f['b_forMITgcm'])
    mask = np.transpose(f['mask_forMITgcm'])
    # Mask grounded ice out of both fields
    bathy[mask==0] = 0
    draft[mask==0] = 0
    
    omask = bathy != 0
    
    bathy, omask = add_bear_ridge_bergs(grid.lon_1d, grid.lat_1d, bathy, omask) 

    if dig_option == 'none':
        print('Not doing digging as per user request')
    elif dig_option == 'bathy':
        print('Digging bathymetry which is too shallow')
        bathy = do_digging(bathy, draft, grid.dz, grid.z_edges, hFacMin=options.hFacMin, hFacMinDr=options.hFacMinDr, dig_option='bathy')
    elif dig_option == 'draft':
        print('Digging ice shelf drafts which are too deep')
        draft = do_digging(bathy, draft, grid.dz, grid.z_edges, hFacMin=options.hFacMin, hFacMinDr=options.hFacMinDr, dig_option='draft')

    print('Zapping ice shelf drafts which are too thin')
    draft = do_zapping(draft, draft!=0, grid.dz, grid.z_edges, hFacMinDr=options.hFacMinDr)[0]        

    # Calculate hFacC and save to the grid for later
    grid.save_hfac(bathy, draft)

    # Write to file
    write_binary(bathy, bathy_file, prec=prec)
    write_binary(draft, draft_file, prec=prec)


def make_ics (grid, ini_TS_file, ini_temp_file, ini_salt_file, pload_file, ini_SI_file, ini_area_file, ini_heff_file, ini_hsnow_file, prec):
    
    # Read temperature and salinity initial conditions from Matlab files (created offline using SALT_WOA18.ini and THETA_WOA18.ini)
    f = loadmat(ini_TS_file)
    INI_t = np.transpose(f['THETA_WOA18'])
    INI_s = np.transpose(f['SALT_WOA18'])

    # Write the files
    write_binary(INI_t, ini_temp_file, prec=prec)
    write_binary(INI_s, ini_salt_file, prec=prec)

    # Remove variables from workspace
    INI_t, INI_s = None, None

    # Calculate the pressure load anomaly
    calc_load_anomaly(grid, pload_file, option=options.pload_option, ini_temp_file=ini_temp_file, ini_salt_file=ini_salt_file, eosType=options.eosType, rhoConst=options.rhoConst, prec=prec, check_grid=False)


    # Read sea ice initial conditions from Matlab files (created offline using SIarea_BSOSE.ini, SIheff_BSOSE.ini and SIhsnow_BSOSE.ini)
    f = loadmat(ini_SI_file)
    INI_SIarea = np.transpose(f['SIarea_BSOSE'])
    INI_SIheff = np.transpose(f['SIheff_BSOSE'])
    INI_SIhsnow = np.transpose(f['SIhsnow_BSOSE'])

    # Write the files
    write_binary(INI_SIarea, ini_area_file, prec=prec)
    write_binary(INI_SIheff, ini_heff_file, prec=prec)
    write_binary(INI_SIhsnow, ini_hsnow_file, prec=prec)

    # Remove variables from workspace
    INI_SIarea, INI_SIheff, INI_SIhsnow = None, None, None


############## USER INPUT HERE #########################
# Path to MITgcm input/ directory for the AMUND case
input_dir = 'mitgcm_run/input/'

print('Building grid')
grid = BasicGrid()

print('Creating topography')
input_topo_file = 'ua_custom/DataForMIT.mat'
make_topo(grid, input_topo_file, input_dir+options.bathyFile, input_dir+options.draftFile, prec=64., dig_option=options.digging)

print('Creating initial conditions')
input_iniTS_file = 'ua_custom/iniTSDataForMIT.mat'
input_iniSI_file = 'ua_custom/iniSIDataForMIT.mat'
make_ics(grid, input_iniTS_file, input_dir+options.ini_temp_file, input_dir+options.ini_salt_file, input_dir+options.pload_file, input_iniSI_file, input_dir+options.ini_area_file, input_dir+options.ini_heff_file, input_dir+options.ini_hsnow_file, prec=64)