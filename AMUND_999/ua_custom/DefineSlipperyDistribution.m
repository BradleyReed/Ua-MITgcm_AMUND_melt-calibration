function [UserVar,C,m,q,muk]=DefineSlipperyDistribution(UserVar,CtrlVar,MUA,F)

persistent FC

x = MUA.coordinates(:,1); y=MUA.coordinates(:,2);

if isempty(FC)
    disp('Persistent FC interpolant is empty')

    fname = sprintf('../FC0-%s.mat',UserVar.UaMITgcm.Experiment);
    fileExisting  = (exist(fullfile(fname), 'file') == 2);

    if ~fileExisting
        if isempty(F.C)
            data = load(UserVar.ACFile,'MUA','F');
            Ctemp = data.F.C;
            xC = data.MUA.coordinates(:,1);
            yC = data.MUA.coordinates(:,2);
            FCtemp = scatteredInterpolant(xC,yC,Ctemp,'linear');
            fprintf('>> Using slipperiness (C) from file: %s \n',UserVar.ACFile);
            C = FCtemp(x,y);
        else
            C = F.C;
        end
        

        % Change C value under floating ice
        disp('>>> Setting C downstream to: 1')

        [GF,~,~,~] = IceSheetIceShelves(CtrlVar,MUA,F.GF);
        [LakeNodes,OceanNodes] = LakeOrOcean3(CtrlVar,MUA,F.GF,[],"Strickt");
        % I = find(GF.NodesDownstreamOfGroundingLines(:));
        C(OceanNodes)=1;
        % C(I(:)) = 1;

        % Find all GL segments
        CtrlVar.PlotGLs = 0;
        [xGL,yGL] = PlotGroundingLines(CtrlVar,MUA,F.GF);
        CtrlVar.PlotGLs = 1;
        k = find(isnan(xGL)); k=[0; k];

        % Find main PIG GL                
        PIGshX = [-1700e3 -1550e3 -1550e3 -1700e3]; 
        PIGshY = [-380e3 -380e3 -230e3 -230e3];
        IN = inpolygon(xGL,yGL,PIGshX,PIGshY); 
        Idx = find(IN==1,1,'first');                
        [~,ID] = min(abs(k-Idx));
        PIGxGL = xGL(k(ID)+1:k(ID+1)-1);
        PIGyGL = yGL(k(ID)+1:k(ID+1)-1);

        % Find GLs inside main PIG GL
        [IN2,ON2] = inpolygon(xGL,yGL,PIGxGL,PIGyGL); 

        IDGLsIN = find(~ON2 & IN2);
        IDGLsINdiff = diff(IDGLsIN);
        k2 = find(IDGLsINdiff>1);
        % There are length(k2)+1 pinning points

        k2 = [0; k2];
        
        for i = 1:length(k2)-1
            % Each pinning point:
            xPin = xGL(IDGLsIN(k2(i)+1 : k2(i+1)));
            yPin = yGL(IDGLsIN(k2(i)+1 : k2(i+1)));

            % Find all nodes inside pinning point GL
            pinIN = inpolygon(F.x,F.y,xPin,yPin); 
            pins = find(pinIN);

            % Find connecting elements/nodes
            if ~isempty(pins)
                for j = 1:length(pins)                        
                    IEle = EleFlooding(CtrlVar,MUA,pins(j),...
                        GF.ElementsDownstreamOfGroundingLines);
                    C(MUA.connectivity(IEle,:)) = 1;
                end
            end
        end

        FC = scatteredInterpolant(x,y,C,'linear');
        
        disp(['Saving FC to run folder: ' fname])
        save(fname,'FC')
    else
        disp(['Loading FC from: ' fname])
        load(fname,'FC')
    end

end

C = FC(x,y);


m = 3;
q = 1 ;      % only needed for Budd sliding law
muk = 0.5 ;   % required for Coulomb friction type sliding law as well as Budd, Tsai, Umbi and Cornford

end