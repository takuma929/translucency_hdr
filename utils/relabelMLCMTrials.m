% created by ACH 25/02/2020
% script to relabel the trials in MLCM

function relabelledResponses = relabelMLCMTrials(response_c);

for i=1:length(response_c)
    relabelledResponses(i,1) = response_c(i,3); % ptpt responses
    relabelledResponses(i,2) = response_c(i,4); %rxn time
    if response_c(i,1) == 1
        relabelledResponses(i,3) = 1;
        relabelledResponses(i,5) = 1;
    elseif response_c(i,1) == 2
        relabelledResponses(i,3) = 1;
        relabelledResponses(i,5) = 2;
    elseif response_c(i,1) == 3
        relabelledResponses(i,3) = 1;
        relabelledResponses(i,5) = 3;
    elseif response_c(i,1) == 4
        relabelledResponses(i,3) = 1;
        relabelledResponses(i,5) = 4;
    elseif response_c(i,1) == 5
        relabelledResponses(i,3) = 1;
        relabelledResponses(i,5) = 5;
        
    elseif response_c(i,1) == 6
        relabelledResponses(i,3) = 2;
        relabelledResponses(i,5) = 1;
    elseif response_c(i,1) == 7
        relabelledResponses(i,3) = 2;
        relabelledResponses(i,5) = 2;
    elseif response_c(i,1) == 8
        relabelledResponses(i,3) = 2;
        relabelledResponses(i,5) = 3;
    elseif response_c(i,1) == 9
        relabelledResponses(i,3) = 2;
        relabelledResponses(i,5) = 4 ; 
    elseif response_c(i,1) == 10
        relabelledResponses(i,3) = 2;
        relabelledResponses(i,5) = 5;
        
    elseif response_c(i,1) == 11
        relabelledResponses(i,3) = 3;
        relabelledResponses(i,5) = 1 ;       
    elseif response_c(i,1) == 12
        relabelledResponses(i,3) = 3;
        relabelledResponses(i,5) = 2;
    elseif response_c(i,1) == 13
        relabelledResponses(i,3) = 3;
        relabelledResponses(i,5) = 3 ;       
    elseif response_c(i,1) == 14
        relabelledResponses(i,3) = 3;
        relabelledResponses(i,5) = 4 ; 
    elseif response_c(i,1) == 15
        relabelledResponses(i,3) = 3;
        relabelledResponses(i,5) = 5;
        
    elseif response_c(i,1) == 16
        relabelledResponses(i,3) = 4;
        relabelledResponses(i,5) = 1 ;
    elseif response_c(i,1) == 17
        relabelledResponses(i,3) = 4;
        relabelledResponses(i,5) = 2 ;        
    elseif response_c(i,1) == 18
        relabelledResponses(i,3) = 4;
        relabelledResponses(i,5) = 3 ;   
     elseif response_c(i,1) == 19
        relabelledResponses(i,3) = 4;
        relabelledResponses(i,5) = 4 ;  
     elseif response_c(i,1) == 20
        relabelledResponses(i,3) = 4;
        relabelledResponses(i,5) = 5;
        
    elseif response_c(i,1) == 21
        relabelledResponses(i,3) = 5;
        relabelledResponses(i,5) = 1 ; 
    elseif response_c(i,1) == 22
        relabelledResponses(i,3) = 5;
        relabelledResponses(i,5) = 2;
    elseif response_c(i,1) == 23
        relabelledResponses(i,3) = 5;
        relabelledResponses(i,5) = 3;
    elseif response_c(i,1) == 24
        relabelledResponses(i,3) = 5;
        relabelledResponses(i,5) = 4;
    elseif response_c(i,1) == 25
        relabelledResponses(i,3) = 5;
        relabelledResponses(i,5) = 5 ;
    end
    
    if response_c(i,2) == 1
        relabelledResponses(i,4) = 1;
        relabelledResponses(i,6) = 1;
    elseif response_c(i,2) == 2
        relabelledResponses(i,4) = 1;
        relabelledResponses(i,6) = 2;
    elseif response_c(i,2) == 3
        relabelledResponses(i,4) = 1;
        relabelledResponses(i,6) = 3;
    elseif response_c(i,2) == 4
        relabelledResponses(i,4) = 1;
        relabelledResponses(i,6) = 4;
    elseif response_c(i,2) == 5
        relabelledResponses(i,4) = 1;
        relabelledResponses(i,6) = 5;
        
    elseif response_c(i,2) == 6
        relabelledResponses(i,4) = 2;
        relabelledResponses(i,6) = 1 ;       
    elseif response_c(i,2) == 7
        relabelledResponses(i,4) = 2;
        relabelledResponses(i,6) = 2;
    elseif response_c(i,2) == 8
        relabelledResponses(i,4) = 2;
        relabelledResponses(i,6) = 3;
    elseif response_c(i,2) == 9
        relabelledResponses(i,4) = 2;
        relabelledResponses(i,6) = 4;
    elseif response_c(i,2) == 10
        relabelledResponses(i,4) = 2;
        relabelledResponses(i,6) = 5;
        
    elseif response_c(i,2) == 11
        relabelledResponses(i,4) = 3;
        relabelledResponses(i,6) = 1 ;       
    elseif response_c(i,2) == 12
        relabelledResponses(i,4) = 3;
        relabelledResponses(i,6) = 2;
    elseif response_c(i,2) == 13
        relabelledResponses(i,4) = 3;
        relabelledResponses(i,6) = 3 ;        
    elseif response_c(i,2) == 14
        relabelledResponses(i,4) = 3;
        relabelledResponses(i,6) = 4;
    elseif response_c(i,2) == 15
        relabelledResponses(i,4) = 3;
        relabelledResponses(i,6) = 5;
        
    elseif response_c(i,2) == 16
        relabelledResponses(i,4) = 4;
        relabelledResponses(i,6) = 1;
    elseif response_c(i,2) == 17
        relabelledResponses(i,4) = 4;
        relabelledResponses(i,6) = 2;
    elseif response_c(i,2) == 18
        relabelledResponses(i,4) = 4;
        relabelledResponses(i,6) = 3;
    elseif response_c(i,2) == 19
        relabelledResponses(i,4) = 4;
        relabelledResponses(i,6) = 4;
    elseif response_c(i,2) == 20
        relabelledResponses(i,4) = 4;
        relabelledResponses(i,6) = 5 ;       

    elseif response_c(i,2) == 21
        relabelledResponses(i,4) = 5;
        relabelledResponses(i,6) = 1 ;
    elseif response_c(i,2) == 22
        relabelledResponses(i,4) = 5;
        relabelledResponses(i,6) = 2;
    elseif response_c(i,2) == 23
        relabelledResponses(i,4) = 5;
        relabelledResponses(i,6) = 3;
    elseif response_c(i,2) == 24
        relabelledResponses(i,4) = 5;
        relabelledResponses(i,6) = 4;
    elseif response_c(i,2) == 25
        relabelledResponses(i,4) = 5;
        relabelledResponses(i,6) = 5;       
    end
end

end


            
