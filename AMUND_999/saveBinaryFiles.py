
# Create the initial topography for MITgcm.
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
# from set_parameters import Options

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
# options = Options()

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

        dySpacing = np.fromfile("D:/UaMITgcm/cases/AMUND/AMUND_999_files/delY_AMUND", dtype='>f8')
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
        self.hfac = calc_hfac(bathy, draft, self.z_edges, hFacMin=0.1, hFacMinDr=10.)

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
        bathy = do_digging(bathy, draft, grid.dz, grid.z_edges, hFacMin=0.1, hFacMinDr=10., dig_option='bathy')
    elif dig_option == 'draft':
        print('Digging ice shelf drafts which are too deep')
        draft = do_digging(bathy, draft, grid.dz, grid.z_edges, hFacMin=0.1, hFacMinDr=10., dig_option='draft')

    print('Zapping ice shelf drafts which are too thin')
    draft = do_zapping(draft, draft!=0, grid.dz, grid.z_edges, hFacMinDr=10.)[0]        

    # Calculate hFacC and save to the grid for later
    grid.save_hfac(bathy, draft)

    # Write to file
    write_binary(bathy, bathy_file, prec=prec)
    write_binary(draft, draft_file, prec=prec)



############## USER INPUT HERE #########################
output_dir = 'ua_custom/'

print('Building grid')
grid = BasicGrid()

print('Creating topography')
input_topo_file = 'ua_custom/DataForMIT.mat'
make_topo(grid, input_topo_file, output_dir+'bathy_AMUND', output_dir+'draft_AMUND', prec=64., dig_option='bathy')