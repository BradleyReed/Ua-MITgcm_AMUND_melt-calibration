function GenerateAmundMITgrid

froot='D:/UaMITgcm/';

fprintf('Generating MITgcm grid for AMUND case...')

% From AMUND_999/mitgcm_run/code/SIZE.h:
nlon = 40*15;
nlat = 25*16;

% From AMUND_999/mitgcm_run/input/data 
xgOrigin = 220;
ygOrigin = -76;
dxSpacing = 0.1;

% Variable spacing in y (LAT) direction
delYfile = 'delY_AMUND';
fid = fopen(delYfile,"r","b");
dySpacing = fread(fid,"real*8");
xgEnd = xgOrigin+nlon*dxSpacing;
csdySpacing = cumsum(dySpacing);
ygEnd = ygOrigin+csdySpacing(end);

% Grid:
lonG = xgOrigin:dxSpacing:xgEnd-dxSpacing;
latG = ygOrigin+[0; csdySpacing(1:end-1)];

% Staggered grid: 
lonC = xgOrigin+0.5*dxSpacing:dxSpacing:xgEnd-0.5*dxSpacing;
latC = ygOrigin+[0; csdySpacing]; latC = 0.5*(latC(1:end-1)+latC(2:end));

% Convert longitude from 0-360 range to -180-180 range
index = lonC > 180; lonC(index) = lonC(index) - 360;
index = lonG > 180; lonG(index) = lonG(index) - 360;

[lonGMIT,latGMIT] = ndgrid(lonG,latG);
[lonCMIT,latCMIT] = ndgrid(lonC,latC);

[UserVar.UaMITgcm.MITgcmCGridX,UserVar.UaMITgcm.MITgcmCGridY] = ll2psxy(latCMIT,lonCMIT,-71,0);
[UserVar.UaMITgcm.MITgcmGGridX,UserVar.UaMITgcm.MITgcmGGridY] = ll2psxy(latGMIT,lonGMIT,-71,0);

UserVar.UaMITgcm.MITgcmCGridlon = lonCMIT;
UserVar.UaMITgcm.MITgcmCGridlat = latCMIT;
UserVar.UaMITgcm.MITgcmGGridlon = lonGMIT;
UserVar.UaMITgcm.MITgcmGGridlat = latGMIT;

UserVar.UaMITgcm.MITgcmCGridlon1 = lonC;
UserVar.UaMITgcm.MITgcmCGridlat1 = latC;
UserVar.UaMITgcm.MITgcmGGridlon1 = lonG;
UserVar.UaMITgcm.MITgcmGGridlat1 = latG;



% Vertical
UserVar.UaMITgcm.nz = 50;     % first part of delZ
UserVar.UaMITgcm.dz = [10.0, 10.0, 10.0, 10.0, 12.0, 14.5, 17.5, 21.0, 25.0, 30.0,...
            35.0, 40.0, 45.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0,...
            50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 60.0,...
          70.0, 80.0, 90.0,105.0,125.0,150.0,175.0,200.0,225.0,250.0,...
        300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0,300.0] ;
z_edges = -cumsum(UserVar.UaMITgcm.dz);
UserVar.UaMITgcm.z_edges = [0; z_edges']; 
UserVar.UaMITgcm.z = 0.5.*(UserVar.UaMITgcm.z_edges(1:end-1) + UserVar.UaMITgcm.z_edges(2:end));

% Save out the data
save('MITgridFileAMUND.mat','UserVar')
fprintf('Done.\n')
