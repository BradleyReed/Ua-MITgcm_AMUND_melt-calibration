function [UserVar,CtrlVar,MeshBoundaryCoordinates]=DefineInitialInputs(UserVar,CtrlVar)

InputDataDirectory='/work/n02/n02/breed/UaMITgcm/Ua_InputData';

UserVar.GeometryInterpolants = [InputDataDirectory,'/GriddedInterpolants_Bedmachinev3PD.mat'];
UserVar.ACFile = [InputDataDirectory,'/IR-P00253-it05000.mat'];
UserVar.RACMO_SMB = [InputDataDirectory,'/SMB_RACMO_1979_2013.mat'];
UserVar.SlidingLaw = 'Weertman';
UserVar.FixedBoundaryFilename = [InputDataDirectory,'/FixedBoundaryPoints_Bedmachinev2_AMUND.mat'];
UserVar.BoundaryCoordinatesFilename = [InputDataDirectory,'/BoundaryCoordinates_Bedmachinev2_AMUND.mat'];

UserVar.RefinedMeshForMITMaskCreation = [InputDataDirectory,'/RefinedMesh_for_MITmask.mat'];

%
CtrlVar.TimeDependentRun = 1;  % {0|1} if true (i.e. set to 1) then the run is a forward transient one, if not
CtrlVar.TotalNumberOfForwardRunSteps = 10e10; % an arbitrary large number
CtrlVar.TotalTime = UserVar.UaMITgcm.runTime;
CtrlVar.Restart = 1;


% Find average dt from previous month (If Ua has already run once)
%   If current month number bigger than 1, then subtract 1 from month but keep same year
if str2double(UserVar.UaMITgcm.StartMonth) > 1 
    prevMonth = str2double(UserVar.UaMITgcm.StartMonth)-1;
    prevMonthStr = sprintf('%02d',prevMonth);
    prevYearStr = UserVar.UaMITgcm.StartYear;

%   If current month number = 1, then subtract 1 from year and make month =12   
else
    prevMonthStr = '12';
    prevYear = str2double(UserVar.UaMITgcm.StartYear)-1;
    prevYearStr = sprintf('%4d',prevYear);
end
prevRunStr = [prevYearStr prevMonthStr];

%   If Ua has already run at least once, then use the previous months mean dt, if not, use the default start dt
if exist([UserVar.UaMITgcm.CentralOutputDirectory prevRunStr '/Ua/matlab_std.out'],'file') > 0
    D = readlines([UserVar.UaMITgcm.CentralOutputDirectory prevRunStr '/Ua/matlab_std.out']);
    idxLines = find(contains(D,'Implicit uvh going from'));
    dts = str2double(extractBetween(D(idxLines),'dt=','. '));
    meanDt = mean(dts(1:end-1)) % Using end-1 because last timestep maybe very small for the output
    CtrlVar.dt = meanDt; %7.5e-3;
    if isnan(CtrlVar.dt) || CtrlVar.dt>(UserVar.UaMITgcm.ATSdtMax/2) % Enforcing a smaller dt in case the prev run had high dt
        CtrlVar.dt = UserVar.UaMITgcm.ATSdtMax/2;
    end
    UaAlreadyRun = true;
else
    CtrlVar.dt = 0.005;
    UaAlreadyRun = false;
end
CtrlVar.ResetTime = 1;
CtrlVar.RestartTime = 0;
CtrlVar.ResetTimeStep = 1;

%
CtrlVar.Parallel.uvhAssembly.parfor.isOn = true;     % assembly over integration points done in parallel using parfor
CtrlVar.Parallel.uvhAssembly.spmd.isOn = true;       % assembly in parallel using spmd over sub-domain (domain decomposition)  
CtrlVar.Parallel.uvhAssembly.spmd.nWorkers = [];  % If left empty, all workers available are used
CtrlVar.Parallel.uvAssembly.spmd.isOn = true;       % assembly in parallel using spmd over sub-domain (domain decomposition)  
CtrlVar.Parallel.uvAssembly.spmd.nWorkers = [];  % If left empty, all workers available are used
CtrlVar.Parallel.isTest = false;
CtrlVar.Parallel.BuildWorkers = true;


%
CtrlVar.TriNodes = 3;
CtrlVar.nip = 6;
CtrlVar.niph = 6;
CtrlVar.kH = 100;
CtrlVar.AdaptMesh = 1;
CtrlVar.ReadInitialMesh = 0;

% timestepping
CtrlVar.ATSdtMax = UserVar.UaMITgcm.ATSdtMax; 
CtrlVar.dtmin = 1e-10;
CtrlVar.ATStimeStepFactorUp = 1.5;
CtrlVar.ATStimeStepFactorDown = 5;
CtrlVar.ATSTargetIterations = 4;

%
CtrlVar.NRitmax = 20;
CtrlVar.uvhDesiredWorkAndForceTolerances = [inf 1e-12];
CtrlVar.uvhDesiredWorkOrForceTolerances = [inf 1e-12];

%
load(UserVar.BoundaryCoordinatesFilename,'MeshBoundaryCoordinates')

%
CtrlVar.DefineOutputsDt = UserVar.UaMITgcm.UaOutputTimes;
            % times (in years) at which Ua needs to call UaOutputs

CtrlVar.WriteRestartFile = 1;
CtrlVar.WriteRestartFileInterval = 50;
CtrlVar.NameOfRestartFiletoWrite = [UserVar.UaMITgcm.Experiment,'-RestartFile.mat'];
CtrlVar.NameOfRestartFiletoRead = CtrlVar.NameOfRestartFiletoWrite;

%
CtrlVar.SlidingLaw = UserVar.SlidingLaw;
CtrlVar.NameOfFileForReadingSlipperinessEstimate = UserVar.ACFile;
CtrlVar.NameOfFileForSavingSlipperinessEstimate = '';
CtrlVar.CisElementBased = 0;   
CtrlVar.AGlenisElementBased = 0;
CtrlVar.NameOfFileForReadingAGlenEstimate = UserVar.ACFile;
CtrlVar.NameOfFileForSavingAGlenEstimate = '';

%
CtrlVar.GeometricalVarsDefinedEachTransienRunStepByDefineGeometry = 'SB';

%
CtrlVar.doplots = 0;
CtrlVar.PlotWaitBar = 0;
CtrlVar.PlotOceanLakeNodes = 0;
CtrlVar.PlotMesh = 0;  
CtrlVar.PlotBCs = 0;

%
CtrlVar.MeltNodesDefinition = 'edge-wise';
CtrlVar.MassBalanceGeometryFeedback = 0;
CtrlVar.MeltRateFactor = 1;

%
% CtrlVar.MeshSizeMin=50;
CtrlVar.MeshSizeMin=500;
CtrlVar.MeshSizeMax=10e3;
CtrlVar.MeshSize=10e3; 
CtrlVar.MeshSizeBoundary=CtrlVar.MeshSize;
CtrlVar.MeshRefinementMethod='explicit:local:newest vertex bisection';
% CtrlVar.MeshAdapt.GLrange=[4000 1000 ; 2000 500; 1000 100];
CtrlVar.MeshAdapt.GLrange=[4000 1000 ; 2000 500];

%
CtrlVar.RefineMeshOnStart = 0;
CtrlVar.InfoLevelAdaptiveMeshing = 1;                                            
CtrlVar.AdaptMeshInitial = 1  ; % remesh in first iteration (Itime=1)  even if mod(Itime,CtrlVar.AdaptMeshInterval)~=0.
CtrlVar.AdaptMeshAndThenStop = 0;    % if true, then mesh will be adapted but no further calculations performed
                                   % useful, for example, when trying out different remeshing options (then use CtrlVar.doAdaptMeshPlots=1 to get plots)
if UaAlreadyRun
    CtrlVar.AdaptMeshMaxIterations = 3;
    CtrlVar.AdaptMeshUntilChangeInNumberOfElementsLessThan = 20;
else
    CtrlVar.AdaptMeshMaxIterations = 10;
    CtrlVar.AdaptMeshUntilChangeInNumberOfElementsLessThan = 0;
end

CtrlVar.SaveAdaptMeshFileName = 'MeshFileAdapt';    %  file name for saving adapt mesh. If left empty, no file is written
CtrlVar.AdaptMeshRunStepInterval = 0 ;
CtrlVar.AdaptMeshTimeInterval = 2; % This should never happen with monthly coupling, but it will stop runstep interval being used as a criteria. Adaption is done at start of run.
CtrlVar.doAdaptMeshPlots = 0; 

%
CtrlVar.ThicknessConstraints = 0;
CtrlVar.ResetThicknessToMinThickness = 1;  % change this later on
CtrlVar.ThickMin = 1;
CtrlVar.ThicknessConstraintsItMax = 1; 


end
