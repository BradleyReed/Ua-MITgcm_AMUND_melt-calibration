function [UserVar,s,b,S,B,rho,rhow,g]=DefineGeometryAndDensities(UserVar,CtrlVar,MUA,F,FieldsToBeDefined)


persistent FB Fs Fb Frho

S=[]; B=[]; b=[]; s=[];

fprintf('\n** DefineGeometry...\n');

if nargin<5
    FieldsToBeDefined='sbSB';
end

x=MUA.coordinates(:,1); y=MUA.coordinates(:,2);

fprintf('Fields to be defined: %s\n',FieldsToBeDefined)


if contains(FieldsToBeDefined,"B")
    if isempty(FB)
        load(UserVar.GeometryInterpolants,'FB');
        fprintf('>> Loaded geometry (FB) from: %s \n', ...
            UserVar.GeometryInterpolants);
    end
    B = FB(x,y);   
end 




if contains(FieldsToBeDefined,"b")
    if isempty(Fb)
        load(UserVar.GeometryInterpolants,'Fb');
        fprintf('>> Loaded geometry (Fb) from: %s \n', ...
            UserVar.GeometryInterpolants);
    end
    b = Fb(x,y);   
end 


if contains(FieldsToBeDefined,"s")
    if isempty(Fs)
        load(UserVar.GeometryInterpolants,'Fs');
        fprintf('>> Loaded geometry (Fs) from: %s \n', ...
            UserVar.GeometryInterpolants);
    end
    s = Fs(x,y);   
end 


if contains(FieldsToBeDefined,'S')
    S = 0*x;
end




fprintf('--- Finished DefineGeometry. \n\n');



%% Densities

fprintf('\n** DefineDensities for: %s \n',CtrlVar.Experiment);

if isempty(Frho)
    load(UserVar.GeometryInterpolants,'Frho');
    fprintf('>> Loaded rho from: %s\n',UserVar.GeometryInterpolants)
else
    fprintf('>> Using rho from: %s\n',UserVar.GeometryInterpolants)
end
    
rho = Frho(MUA.coordinates(:,1),MUA.coordinates(:,2));

rho(rho<100) = 100;
rho(rho>917) = 917;

rhow=1027; 
            
g=9.81/1000;

fprintf('--- Finished DefineDensities. \n\n');

end