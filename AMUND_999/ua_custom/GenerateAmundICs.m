function GenerateAmundICs

currentFolder = cd;

%% User options

% Sea ice
doSIPlots=0;
saveSIData=1;


% T,S
doTSPlots=0;
makeTSVideo=0;
saveTSData=1;

inRoot='D:\UaMITgcm\cases\AMUND\AMUND_999_files';
outRoot = cd;



%% Load data

fileExisting  = (exist(fullfile(currentFolder, 'MITgridFileAMUND.mat'), 'file') == 2);

if ~fileExisting
    GenerateAmundMITgrid
end
disp('Loading MITgcm grid')
load('MITgridFileAMUND.mat','UserVar')

lonCMIT = UserVar.UaMITgcm.MITgcmCGridlon;
latCMIT = UserVar.UaMITgcm.MITgcmCGridlat;

z_edges = UserVar.UaMITgcm.z_edges;


% Sea ice ini files

fid = fopen([inRoot '/SIarea_BSOSE.ini'],"r","b");
SIarea_BSOSE = fread(fid,"real*8");
SIarea_BSOSE = reshape(SIarea_BSOSE,600,400);

fid = fopen([inRoot '/SIheff_BSOSE.ini'],"r","b");
SIheff_BSOSE = fread(fid,"real*8");
SIheff_BSOSE = reshape(SIheff_BSOSE,600,400);

fid = fopen([inRoot '/SIhsnow_BSOSE.ini'],"r","b");
SIhsnow_BSOSE = fread(fid,"real*8");
SIhsnow_BSOSE = reshape(SIhsnow_BSOSE,600,400);



% SALT and THETA ini files

% SALT_WOA18
% SALT_WOA18_annual
% SALT_WOA18_dig_annual

fid = fopen([inRoot '/SALT_WOA18.ini'],"r","b");
SALT_WOA18 = fread(fid,"real*8");
SALT_WOA18 = reshape(SALT_WOA18,600,400,50);
SALT_WOA18_ORIG = SALT_WOA18;

% THETA_WOA18
% THETA_WOA18_annual
% THETA_WOA18_dig_annual

fid = fopen([inRoot '/THETA_WOA18.ini'],"r","b");
THETA_WOA18 = fread(fid,"real*8");
THETA_WOA18 = reshape(THETA_WOA18,600,400,50);
THETA_WOA18_ORIG = THETA_WOA18;

% Load new geometry files

load('DataForMIT.mat','mask_forMITgcm')



%% Sea ice

if doSIPlots
    figure; 
    pcolor(lonCMIT,latCMIT,SIarea_BSOSE); shading flat; colorbar; 
    title('SIarea_BSOSE','interp','none')
    % xlim([-140 -80]); ylim([-76 -70]); 
    % set(gca,'DataAspectRatio',[29.9500    6.8457    1.000])
    
    figure; 
    pcolor(lonCMIT,latCMIT,SIheff_BSOSE); shading flat; colorbar; 
    title('SIheff_BSOSE','interp','none')
    
    figure; 
    pcolor(lonCMIT,latCMIT,SIhsnow_BSOSE); shading flat; colorbar; 
    title('SIhsnow_BSOSE','interp','none')
end


% Make backups
SIarea_BSOSE_orig=SIarea_BSOSE;
SIheff_BSOSE_orig=SIheff_BSOSE;
SIhsnow_BSOSE_orig=SIhsnow_BSOSE;


% Adjustments to be made based on differences in geometry (mask)
nlon = 40*15; nlat = 25*16;
% fid=fopen(inRoot+"/bathy_AMUND","r","b"); data1d=fread(fid,'real*8');
disp('Loading: bathy_AMUND')
fid=fopen("bathy_AMUND","r","b"); data1d=fread(fid,'real*8');
bathy_AMUND = reshape(data1d,nlon,nlat);

% fid=fopen(inRoot+"/draft_AMUND","r","b"); data1d=fread(fid,'real*8');
disp('Loading: draft_AMUND')
fid=fopen("draft_AMUND","r","b"); data1d=fread(fid,'real*8');
draft_AMUND = reshape(data1d,nlon,nlat);

% MASK?
mask_AMUND=draft_AMUND;
mask_AMUND(bathy_AMUND==0)=0;
mask_AMUND(bathy_AMUND<0)=2;
mask_AMUND(draft_AMUND<0)=1;
mask_Diff=mask_AMUND-mask_forMITgcm;


% Make SI=0 where: 
SIidx0=(mask_forMITgcm==0 & mask_Diff==1) | ...
     (mask_forMITgcm==1 & mask_Diff==1) | ...
     (mask_forMITgcm==1 & mask_Diff==-1) | ...
     (mask_forMITgcm==0 & mask_Diff==2);

% Add sea ice value (nearest neighbour?) where (but not Bear Ridge):
xBearRidge=[-109 -109 -111.5 -111.5];
yBearRidge=[-73 -74.4 -74.4 -73];
inBear=inpolygon(lonCMIT,latCMIT,xBearRidge,yBearRidge);

SIidxA=(mask_forMITgcm==2 & mask_Diff==-2 & ~inBear) | ...
     (mask_forMITgcm==2 & mask_Diff==-1);


SIarea_BSOSE(SIidx0)=0;
SIarea_BSOSE(SIidxA)=nan;
SIarea_BSOSE=fillmissing(SIarea_BSOSE,'spline');

SIheff_BSOSE(SIidx0)=0;
SIheff_BSOSE(SIidxA)=nan;
SIheff_BSOSE=fillmissing(SIheff_BSOSE,'spline');

SIhsnow_BSOSE(SIidx0)=0;
SIhsnow_BSOSE(SIidxA)=nan;
SIhsnow_BSOSE=fillmissing(SIhsnow_BSOSE,'spline');


% USE THESE NAMES. AND MAKE SURE IN CONFIG_OPTIONS
% AreaFile = 'SIarea_BSOSE.ini',
% HeffFile = 'SIheff_BSOSE.ini',
% HsnowFile = 'SIhsnow_BSOSE.ini',


if saveSIData
    svname=sprintf('iniSIDataForMIT.mat');
    save(svname,'SIarea_BSOSE','SIheff_BSOSE','SIhsnow_BSOSE')
end



%% T,S

methd='fillMiss2'; % 'inpaintNans';'inpaintNans3';'ScattInt'; 'fillMiss2'; ScattInt3
intMeth='nearest'; % (ScattInt: linear, nearest, natural) (fm2: nearest, linear, natural, cubic, v4)
extMeth='nearest'; % linear, nearest

str1=''; str2='';

% clc; close all

if doTSPlots
    f1=figure; tl=tiledlayout(2,2,'TileSpacing','tight');
    ax1=nexttile; ax2=nexttile; ax3=nexttile; ax4=nexttile; 
    distFig('screen','R')
end


if makeTSVideo
    iFrame=0; VidFrameRate=1;  % frames per sec
    if ~isempty(intMeth); str1=['_' intMeth]; str2=['_' extMeth]; end
    videoName=sprintf('%s/videoFR%d_%s%s%s',outRoot,VidFrameRate,methd,str1,str2);
    vidObj = VideoWriter(videoName,'MPEG-4');
    vidObj.FrameRate=VidFrameRate;  
    open(vidObj);
end

if contains(methd,'inpaint') || contains(methd,'fillMiss')
    SALT_WOA18_new = SALT_WOA18_ORIG;
    THETA_WOA18_new = THETA_WOA18_ORIG;
    
    IDX = SALT_WOA18_ORIG==0; 
    SALT_WOA18_new(IDX) = nan; 
    THETA_WOA18_new(IDX) = nan;
    
    if strcmp(methd,'inpaintNans3')
        SALT_WOA18_new = inpaint_nans3(SALT_WOA18_new,1); 
        THETA_WOA18_new = inpaint_nans3(THETA_WOA18_new,1);
    end

elseif strcmp(methd,'ScattInt')
    SALT_WOA18_new = nan(size(SALT_WOA18_ORIG));
    THETA_WOA18_new = nan(size(THETA_WOA18_ORIG));
end

  
for i=1:50
    fprintf('Processing: %d of 50\n',i)

    if strcmp(methd,'ScattInt')
        IDX=SALT_WOA18_ORIG(:,:,i)==0;
        SALT_WOA18_temp = SALT_WOA18_ORIG(:,:,i); SALT_WOA18_temp(IDX) = [];
        THETA_WOA18_temp = THETA_WOA18_ORIG(:,:,i); THETA_WOA18_temp(IDX) = [];
        lonNew = lonCMIT; latNew = latCMIT; 
        lonNew(IDX) = []; latNew(IDX) = []; 
        Fsalt = scatteredInterpolant(lonNew',latNew',SALT_WOA18_temp',intMeth,extMeth);
        Ftheta = scatteredInterpolant(lonNew',latNew',THETA_WOA18_temp',intMeth,extMeth);
        SALT_WOA18_new(:,:,i) = Fsalt(lonCMIT,latCMIT);
        THETA_WOA18_new(:,:,i) = Ftheta(lonCMIT,latCMIT);

    elseif strcmp(methd,'inpaintNans')
        SALT_WOA18_new(:,:,i)=inpaint_nans(SALT_WOA18_new(:,:,i));
        THETA_WOA18_new(:,:,i)=inpaint_nans(THETA_WOA18_new(:,:,i));

    elseif strcmp(methd,'fillMiss2')
        SALT_WOA18_new(:,:,i)=fillmissing2(SALT_WOA18_new(:,:,i),intMeth);
        THETA_WOA18_new(:,:,i)=fillmissing2(THETA_WOA18_new(:,:,i),intMeth);
    end


    if doTSPlots
        % Original
        pcolor(ax1,lonCMIT,latCMIT,SALT_WOA18_ORIG(:,:,i)); 
        shading(ax1,'flat'); colorbar(ax1);    
        tstr2=sprintf('z=[%.1f %.1f]m',z_edges(i), z_edges(i+1));
        title(ax1,{['SALT_WOA18 i=' num2str(i)]; tstr2},'interp','none'); 
        clim(ax1,[32 35])
        hold(ax1,'on')
        contour(ax1,lonCMIT,latCMIT,mask_forMITgcm,[2,2],'b','linew',0.5)
        contour(ax1,lonCMIT,latCMIT,mask_forMITgcm,[1,1],'k','linew',2)
    
        pcolor(ax2,lonCMIT,latCMIT,THETA_WOA18_ORIG(:,:,i)); 
        shading(ax2,'flat'); colorbar(ax2);    
        tstr2=sprintf('z=[%.1f %.1f]m',z_edges(i), z_edges(i+1));
        title(ax2,{['THETA_WOA18 i=' num2str(i)]; tstr2},'interp','none'); 
        clim(ax2,[-4 4]); colormap(ax2,cmocean('balance'))
        hold(ax2,'on') 
        contour(ax2,lonCMIT,latCMIT,mask_forMITgcm,[2,2],'b','linew',0.5)
        contour(ax2,lonCMIT,latCMIT,mask_forMITgcm,[1,1],'k','linew',2)
        
        pause(1)    
        pcolor(ax3,lonCMIT,latCMIT,SALT_WOA18_new(:,:,i)); 
        shading(ax3,'flat'); colorbar(ax3);    
        tstr2=sprintf('z=[%.1f %.1f]m',z_edges(i), z_edges(i+1));
        title(ax3,{['SALT_WOA18_new i=' num2str(i)]; tstr2},'interp','none'); 
        clim(ax3,[32 35])
        hold(ax3,'on')
        contour(ax3,lonCMIT,latCMIT,mask_forMITgcm,[2,2],'b','linew',0.5)
        contour(ax3,lonCMIT,latCMIT,mask_forMITgcm,[1,1],'k','linew',2)
    
        pcolor(ax4,lonCMIT,latCMIT,THETA_WOA18_new(:,:,i)); 
        shading(ax4,'flat'); colorbar(ax4);    
        tstr2=sprintf('z=[%.1f %.1f]m',z_edges(i), z_edges(i+1));
        title(ax4,{['THETA_WOA18_new i=' num2str(i)]; tstr2},'interp','none'); 
        clim(ax4,[-4 4]); colormap(ax4,cmocean('balance'))
        hold(ax4,'on') 
        contour(ax4,lonCMIT,latCMIT,mask_forMITgcm,[2,2],'b','linew',0.5)
        contour(ax4,lonCMIT,latCMIT,mask_forMITgcm,[1,1],'k','linew',2)
        pause(4)    
    
        title(tl,[methd str1 str2],'interp','none')
    
        % Video frames
        if makeTSVideo                
            iFrame=iFrame+1;
            Frame = getframe(gcf);
            writeVideo(vidObj,Frame);
        end
    end
end

if makeTSVideo
    close(vidObj);
%     close all
end


if saveTSData
    SALT_WOA18=SALT_WOA18_new;
    THETA_WOA18=THETA_WOA18_new;
    svname=sprintf('iniTSDataForMIT.mat');
    save(svname,'SALT_WOA18','THETA_WOA18')
end


% The above file is read in the script setup_uamit_amund.py
% and then salt and theta ini files are generated with these names:

% hydrogThetaFile = 'THETA_WOA18.ini',
% hydrogSaltFile = 'SALT_WOA18.ini',


