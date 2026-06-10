function [UserVar,AGlen,n]=DefineAGlenDistribution(UserVar,CtrlVar,MUA,F)

persistent FAGlen

if exist(UserVar.ACFile)~=2
    error('Cannot find AGlen file %s\n',UserVar.ACFile);
else
    if isempty(FAGlen)
        data = load(UserVar.ACFile,'MUA','F');
        AGlen = data.F.AGlen;
        xA = data.MUA.coordinates(:,1);
        yA = data.MUA.coordinates(:,2);
        FAGlen = scatteredInterpolant(xA,yA,AGlen); 
        fprintf(['\n Read rate factor from file ',UserVar.ACFile,' \n']);
    end
    
    x = MUA.coordinates(:,1); y = MUA.coordinates(:,2);
    AGlen = FAGlen(x,y);
end

n = 3;

end