function GenerateInitialDataForMITFile
%% Generate:
% MITgridFileAMUND.mat  : grid file
% DataForMIT.mat        : bathy, draft, mask file
% iniSIDataForMIT.mat   : Initial conditions for sea ice
% iniTSDataForMIT.mat   : Initial conditions for SALT and THETA

currentFolder = cd;

addpath(genpath('D:\UaMITgcm\uamitgcm_archer2\UaSource_beta_19Jan2024\'))


%% Generate MITgcm grid for AMUND case

fileExisting  = (exist(fullfile(currentFolder, 'MITgridFileAMUND.mat'), 'file') == 2);
if ~fileExisting
    GenerateAmundMITgrid
end
disp('Loading MITgcm grid')
load('MITgridFileAMUND.mat','UserVar')

UserVar.UaMITgcm.Experiment = 'AMUND_400c'; % <<-----------------------------------------


%% Read Ua restart file with geometry


addpath(genpath('D:\Ua\UaRuns\AMUND\Results\002_Inv'))


UserVar.initialUaFile = 'Ua_restartfile.mat'; % <<-----------------------------------------
fprintf('Loading Ua restart file: %s\n',UserVar.initialUaFile)
load(UserVar.initialUaFile)

CtrlVar = CtrlVarInRestartFile;  UserVar0 = UserVarInRestartFile;
UserVar = MergeStructs(UserVar0,UserVar);

CtrlVar.Experiment = UserVar.UaMITgcm.Experiment;

% Directory structure has changed since these Ua runs were done
UserVar.LocalDataDirectory = 'D:\Ua\UaRuns\AMUND\Data\';
UserVar.RootDirectory = 'D:\Ua\UaRuns\AMUND\';

UserVar.GeometryInterpolants = 'GriddedInterpolants_geometry.mat'; % <--- Used for Bed elevation
UserVar.smbFilename = 'GriddedInterpolants_smb.mat';
UserVar.RACMO_SMB = UserVar.smbFilename;

UserVar.ACFile = UserVar.initialUaFile;

UserVar.FixedBoundaryFilename = 'FixedBoundaryPoints_AMUND.mat';



%% Generate mask

MUA_old = MUA; F_old = F; l_old = l; BCs_old = BCs; GF_old = GF;

fileExisting  = (exist(fullfile(currentFolder, 'RefinedMesh_for_MITmask.mat'), 'file') == 2);
if ~fileExisting
    %% Refine mesh for definition of the mask: 
    % maximum spacing between Ua nodes should be less than the MITgcm grid resolution
    
    disp('Refining mesh')

    % MIT grid resolution:
    dX_MIT = UserVar.UaMITgcm.MITgcmCGridX(2,1)-UserVar.UaMITgcm.MITgcmCGridX(1,1);
    dY_MIT = UserVar.UaMITgcm.MITgcmCGridY(1,2)-UserVar.UaMITgcm.MITgcmCGridY(1,1);
    dXmax = abs(min(dX_MIT,dY_MIT));

    CtrlVar.AdaptMesh=1;
    CtrlVar.MeshRefinementMethod='explicit:local:newest vertex bisection';
    CtrlVar.AdaptMeshInitial=1;
    CtrlVar.AdaptMeshMaxIterations=20;
    CtrlVar.TimeDependentRun=0;
    CtrlVar.doplots=0; CtrlVar.doAdaptMeshPlots=0; CtrlVar.InfoLevelAdaptiveMeshing=1;
    CtrlVar.MeshSizeMax=dXmax/4;
    CtrlVar.MeshSize=dXmax/4;
    CtrlVar.MeshSizeMin=dXmax/4;
    CtrlVar.MeshAdapt.GLrange=[];

    RunInfo=UaRunInfo;
    CtrlVar.WriteRunInfoFile=0;

    UserVar.UaMITgcm.AdaptFullDomain = 1;

    [~,~,F_old,l_old,~,Ruv_old,Lubvb] = uv(UserVar,RunInfo,CtrlVar,MUA_old,BCs_old,F_old,l_old);
    [~,~,MUA_new,~,~,~] = AdaptMesh(UserVar,RunInfo,CtrlVar,MUA_old,BCs_old,F_old,l_old,Ruv_old,Lubvb);
    save('RefinedMesh_for_MITmask.mat','MUA_new','-v7.3');
else
    disp('Loading refined mesh')
    load('RefinedMesh_for_MITmask.mat');
end

disp('Mapping Ua variables onto refined mesh')
[~,~,F_new,~,~] = MapFbetweenMeshes(UserVar,[],CtrlVar,MUA_old,MUA_new,F_old,BCs_old,l_old);
GF_new = GL2d(F_new.B,F_new.S,F_new.h,F_new.rhow,F_new.rho,MUA_new.connectivity,CtrlVar);

xUa_new = MUA_new.coordinates(:,1); yUa_new = MUA_new.coordinates(:,2);
xUa_old = MUA_old.coordinates(:,1); yUa_old = MUA_old.coordinates(:,2);

lonCMIT = UserVar.UaMITgcm.MITgcmCGridlon; % 2d arrays
latCMIT = UserVar.UaMITgcm.MITgcmCGridlat;
lonGMIT = UserVar.UaMITgcm.MITgcmGGridlon; % 2d arrays
latGMIT = UserVar.UaMITgcm.MITgcmGGridlat;
[latUa_new,lonUa_new] = psxy2ll(xUa_new,yUa_new,-71,0);

    
[nx,ny] = size(lonCMIT);

Mask = 0*lonCMIT(:);


%% Generate edges of MITgcm grid cells. 
% The MITgcm grid is always assumed to be rectangular 

disp('Generating mask')

MITXedges = [lonGMIT(:,1); 2*lonCMIT(end,1)-lonGMIT(end,1)];
MITYedges = [latGMIT(1,:) 2*latCMIT(1,end)-latGMIT(1,end)]';

% Assign ice shelf mask
% criterion: every MIT cell that countains melt nodes is given mask value 1
% (ice shelf)

[MeltNodesNew,~]=SpecifyMeltNodes(CtrlVar,MUA_new,GF_new);

[Nmeltnodes,~,~] = histcounts2(lonUa_new(MeltNodesNew),latUa_new(MeltNodesNew),MITXedges,MITYedges);
Mask(Nmeltnodes>0)=1;

% Assign open ocean mask
% criterion: every MIT cell that does not countain any Ua nodes is given mask value 2
% (open ocean)
[NUanodes,~,~] = histcounts2(lonUa_new,latUa_new,MITXedges,MITYedges);
Mask(NUanodes==0) = 2;

% Check internal boundaries and set to grounded ice
I = find(isnan(MUA_new.Boundary.x));
I = [I;length(MUA_new.Boundary.x)+1];

for ii=1:length(I)-1
    J = inpoly2([lonCMIT(:) latCMIT(:)],[MUA_new.Boundary.x(I(ii)+1:I(ii+1)-1) MUA_new.Boundary.y(I(ii)+1:I(ii+1)-1)]);
    Mask(J) = 0;
end

% correction at corners
I = (lonCMIT(:)>-90 & latCMIT(:)<-74); Mask(I) = 0;
I = (lonCMIT(:)<-138 & latCMIT(:)<-75.6); Mask(I) = 0;
I = (lonCMIT(:)>-80.65 & latCMIT(:)<-73.5); Mask(I) = 0;


% Make some changes to the mask at the west and east domain edges
I = (lonCMIT(:)<-139.75 & latCMIT(:)<-75.25); Mask(I) = 0;
I = (lonCMIT(:)>-80.2 & latCMIT(:)<-72.95); Mask(I) = 0;

mask_forMITgcm = Mask(:);

%% Generate b and B fields

disp('Generating b and B fields')

% Obtain bed at MITgcm tracer points via DefineGeometry
MITmesh.coordinates = [UserVar.UaMITgcm.MITgcmCGridX(:) UserVar.UaMITgcm.MITgcmCGridY(:)];
UserVar.GeometryInterpolants='GriddedInterpolants_Bedmachinev3PD';
[~,~,~,~,B_forMITgcm,~] = DefineGeometryAndDensities(UserVar,CtrlVar,MITmesh,[],'B');

% We use a linear interpolation to map the Ua draft onto the MITgcm grid. Note that more sophisticated
% methods can be implemented, such as 'data binning'. If the MITgcm tracer points are a subset of the Ua nodes then
% interpolation is not required
Fb = scatteredInterpolant(xUa_old,yUa_old,F_old.b,'linear');
b_forMITgcm = Fb(UserVar.UaMITgcm.MITgcmCGridX(:),UserVar.UaMITgcm.MITgcmCGridY(:));




% finally, we perform a few consistency checks:
% -> b_forMITgcm=0 for open ocean
% -> B_forMITgcm = b_forMITgcm wherever the mask indicates that the
% ice is grounded
% -> B_forMITgcm < b_forMITgcm wherever the mask indicates that the
% ice is afloat. If this is not the case, then the bed is carved
% away
% -> b_forMITgcm<0 wherever the mask indicates that the ice is afloat.
%    If this is not the case, the mask is edited to say the ice is
%    grounded, and the draft is set to the bathymetry.

disp('Running consistency checks');

disp(['There are ',num2str(nnz((mask_forMITgcm==2).*(b_forMITgcm~=0))),' open-ocean points with nonzero ice shelf draft']);
b_forMITgcm(mask_forMITgcm==2) = 0;

disp(['There are ',num2str(nnz((mask_forMITgcm==0).*(B_forMITgcm~=b_forMITgcm))),' grounded points where ice draft does not equal bedrock depth']);
B_forMITgcm(mask_forMITgcm==0) = b_forMITgcm(mask_forMITgcm==0);

disp(['There are ',num2str(nnz((mask_forMITgcm==1).*(B_forMITgcm>=b_forMITgcm))),' ice shelf points with negative water column thickness']);
Ierr = find((mask_forMITgcm==1).*(B_forMITgcm>=b_forMITgcm));
B_forMITgcm(Ierr) = b_forMITgcm(Ierr)-1;

disp(['There are ',num2str(nnz((mask_forMITgcm==1).*(b_forMITgcm>0))),' ice shelf points with positive draft']);
Ipos = find((mask_forMITgcm==1).*(b_forMITgcm>0));
b_forMITgcm(Ipos) = B_forMITgcm(Ipos);
mask_forMITgcm(Ipos) = 0;

b_forMITgcm(mask_forMITgcm==0) = 0;
B_forMITgcm(mask_forMITgcm==0) = 0;


%% make sure that output fields are 2D
mask_forMITgcm = reshape(mask_forMITgcm,nx,ny);
B_forMITgcm = reshape(B_forMITgcm,nx,ny);
b_forMITgcm = reshape(b_forMITgcm,nx,ny);

figure; pcolor(lonCMIT,latCMIT,mask_forMITgcm); shading flat
hold on;
DA=get(gca,'DataAspectRatio');

CtrlVar.PlotGLs=0; [xGL,yGL]=PlotGroundingLines(CtrlVar,MUA_new,F_new.GF);

[latUa_newGL,lonUa_newGL] = psxy2ll(xGL,yGL,-71,0);
[latUa_newBoundary,lonUa_newBoundary] = psxy2ll(MUA_new.Boundary.x,MUA_new.Boundary.y,-71,0);

plot(lonUa_newBoundary,latUa_newBoundary,'-k');
plot(lonUa_newGL,latUa_newGL,'-w');
set(gca,'DataAspectRatio',DA)


%% now save B, b and mask
UserVar.UaMITgcm.UaDraftFileName='DataForMIT.mat';

fileExisting  = (exist(fullfile(currentFolder, ['./',UserVar.UaMITgcm.UaDraftFileName]), 'file') == 2);

if ~fileExisting
    disp(['Saving data to: ' UserVar.UaMITgcm.UaDraftFileName])
    save(['./',UserVar.UaMITgcm.UaDraftFileName],'B_forMITgcm','b_forMITgcm','mask_forMITgcm');
end


disp('Done')
