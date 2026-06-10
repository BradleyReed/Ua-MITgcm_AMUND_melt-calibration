function [UserVar,EleSizeDesired,ElementsToBeRefined,ElementsToBeCoarsened]=...
            DefineDesiredEleSize(UserVar,CtrlVar,MUA,x,y,EleSizeDesired,ElementsToBeRefined,ElementsToBeCoarsened,s,b,S,B,rho,rhow,ub,vb,ud,vd,GF,NodalErrorIndicators)
        

if ~isfield(UserVar.UaMITgcm,'AdaptFullDomain')

    switch lower(CtrlVar.MeshRefinementMethod)
    %     
        case 'explicit:global' 
    %         
    %         % when using global mesh refinement, return EleSizeIndicator defined at nodes
    % 
            EleSizeIndicator=EleSizeDesired;
    
            xmin=-1700e3   ; xmax=-1500e3 ; ymin=-400e3 ; ymax=-200e3;
            ind=x< xmax & x>xmin & y>ymin & y< ymax ;
    
            EleSizeIndicator(GF.node<0.1 & ind)=UserVar.MeshSizeIceShelves;
            EleSizeDesired=min(EleSizeDesired,EleSizeIndicator);     
          
        
        case 'explicit:local:newest vertex bisection'
    %         
    %         % When using local mesh refinement, return ElementsToBeRefined and ElementsToBeCoarsened defined over elements
    %         %
    %         % ElementsToBeCoarsened is only used in combination with the 'newest vertex bisection' local mesh-refinement method 
    
            % D=load('IR-P00101-it10000.mat');          
    
            % uv0=hypot(D.F.ub,D.F.vb);
            % Fuv0=scatteredInterpolant(D.F.x,D.F.y,uv0);
    
            % uv=Fuv0(x,y);
            % I=uv>500; % Only refine where speeds > 500m/yr
            % IndEle=Nodes2EleMean(MUA.connectivity,I);
    
    
            % xmin=-1625e3   ; xmax=-1560e3 ; ymin=-280e3 ; ymax=-240e3;
            % ind=MUA.xEle < xmax & MUA.xEle > xmin & MUA.yEle >ymin & MUA.yEle < ymax ;
      
            % ElementsToBeRefined(~ind)=false; 
    

            if all(ub==0)
                D = load(UserVar.ACFile);
                Fuv = scatteredInterpolant(D.F.x,D.F.y,hypot(D.F.ub,D.F.vb));
                uv = Fuv(MUA.coordinates(:,1),MUA.coordinates(:,2));
            else
                uv = hypot(ub,vb);
            end


            meanEleSpeed = Nodes2EleMean(MUA.connectivity,uv);
            indSp = meanEleSpeed>500;
      
            ElementsToBeRefined(~indSp)=false; 
    
    end
end