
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
ny = 400    # first part of delY
nz = 50     # first part of delZ
dz = [10.0, 10.0, 10.0, 10.0, 12.0, 14.5, 17.5, 21.0, 25.0, 30.0,
            35.0, 40.0, 45.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0,
            50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 60.0,
          70.0, 80.0, 90.0,105.0,125.0,150.0,175.0,200.0,225.0,250.0,
        300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0]   # second part of delZ
dz = np.array(dz)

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

        dySpacing = np.fromfile("/work/n02/n02/shared/baspog/AMUND_files/delY_AMUND", dtype='>f8')
        csdySpacing = np.cumsum(dySpacing);

        self.lat_1d =-76+(np.insert(csdySpacing,0,0))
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