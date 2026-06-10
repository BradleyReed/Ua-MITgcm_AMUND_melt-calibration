function [UserVar,as,ab]=DefineMassBalance(UserVar,CtrlVar,MUA,F)

persistent Fas Fab

fprintf('\n** DefineMassBalance');         

          
x = MUA.coordinates(:,1); y=MUA.coordinates(:,2);


%% ------------------ Surface mass balance ------------------

if isempty(Fas)
    load(UserVar.RACMO_SMB,'xRACMO','yRACMO','SMB_av');
    fprintf('>> Loaded surface mass balance (as) from: %s\n',UserVar.RACMO_SMB)
    Fas = scatteredInterpolant(xRACMO(:),yRACMO(:),SMB_av(:),'natural','nearest');
end

as=Fas(x,y);


if any(isnan(as))
    as(isnan(as)) = nanmean(as);
    disp('>> Corrected for NaNs in surface mass balance');
end


%% ------------------ Basal mass balance ------------------

%% Basal melt rates using input from MITgcm

%ab is defined on a grid (x,y)  I need to check in the future if coordinates are defined on the same grid and if not then do an
%interpolation
if isempty(Fab)

    if isfield(UserVar.UaMITgcm,'MITgcmMelt')
        % only use non-zero melt values in interpolant to allow for some
        % extrapolation if needed
        I = UserVar.UaMITgcm.MITgcmMelt(:)==0;
        Fab = scatteredInterpolant(UserVar.UaMITgcm.MITgcmCGridX(~I),...
            UserVar.UaMITgcm.MITgcmCGridY(~I),UserVar.UaMITgcm.MITgcmMelt(~I),'natural','nearest');
    end
end

if isfield(UserVar.UaMITgcm,'MITgcmMelt')
    ab = Fab(x,y);

    % Convert melt rates from freshwater equivalent to ice density equivalent
    ab = ab*1000./F.rho;
else
    ab = 0.*as;
end



% New criteria:
% ab(F.GF.node>0.5) = 0;

% [LakeNodes,OceanNodes] = LakeOrOcean3(CtrlVar,MUA,F.GF,[],"Strickt");
[LakeNodes,OceanNodes] = LakeOrOcean3(CtrlVar,MUA,F.GF,[],"Relaxed");
ab(~OceanNodes | LakeNodes) = 0; 

I=(F.h<CtrlVar.ThickMin+0.5 & ab<0); ab(I)=0;  % do not melt ice shelf away 
% %where ice thickness is less than 0.5m away from minimum ice thickness.


fprintf('--- Finished DefineMassBalance. \n\n');


end