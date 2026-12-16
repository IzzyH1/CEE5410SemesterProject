$ontext
CEE 6410 Fall 2026

Problem Description:


Isabel I. Hinton, Madison Wilcox
Date
isabel.hinton@usu.edu, a02407759@usu.edu
$offtext

*1. Define the sets
SETS res reservoirs /FlamingGorge, Navajo, BlueMesa, LakePowell/
     t months /1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12/

* model will be run with each scenario    
    scenario inflow scenario /low, high/; 


*2. Define the input data

Table low_inflow(res,t) unregulated inflow occuring monthly in low scenario (acft)
                1       2       3       4       5       6       7       8       9       10      11      12
FlamingGorge   35000    39000   29000   11000   13000   32000   42000   68000   147000  79000   23000   17000 
Navajo         50000    31000   21000   9000    11000   34000   63000   103000  76000   13000   10000   12000   
BlueMesa       29000    20000   16000   7000    7000    12000   26000   96000   117000  42000   23000   15000 
LakePowell     400000   350000  250000  104000  113000  190000  316000  768000  993000  316000  135000  135000;

Table high_inflow(res,t) unregulated inflow occuring monthly in high scenario (acft)
               1       2       3       4       5       6       7       8       9       10      11      12
FlamingGorge  35000    39000   29000   53000   63000   152000  203000  324000  700000  375000  112000  81000   
Navajo        50000    31000   21000   46000   55000   171000  319000  524000  387000  68000   52000   59000
BlueMesa      29000    20000   16000   26000   24000   45000   95000   353000  430000  155000  83000   55000
LakePowell    400000   350000  250000  477000  518000  871000  1451000 3525000 4562000 1451000 622000  622000;



PARAMETERS
*   inflow(res,t,scenario) unregulated inflow occuring monthly in all scenarios (acft)
*       /low low_inflow(res,t), high high_inflow(res,t)/ 
    initstorage(res) initial storage of each reservoir based on storage as of 08-31-2026 (acft)
        /FlamingGorge 2580000, Navajo 807000, BlueMesa 178000, LakePowell 5140000/
    evaprate(res) evaporation rate of each reservoir approximated by dividing 2024 consumptive uses and losses evap by 12 (acft per month)
        /FlamingGorge 6411, Navajo 676, BlueMesa 2010, LakePowell 22560/
    powerrate(res) rate of power generated per water released through turbines (MWhr per acft)
        /FlamingGorge 0.376, Navajo 0.369, BlueMesa 0.256, LakePowell 0.437/
    minSTR(res) minimum allowed storage of each reservoir- minimum power storage *1.1 (Navajo is based on NIIP elevation) (acft)
        /FlamingGorge 193012, Navajo 662000, BlueMesa 88046, LakePowell 3830076/
    maxPR(res) maximum monthly power release for each reservoir (acft)
        /FlamingGorge 295793, Navajo 3327, BlueMesa 247104, LakePowell 2212700/;

Scalars
    LBDelivery desired annual release from Lake Powell (acft) /7480000/;



VARIABLES
*Decision Variables    
    PR(res,t) Power Release through each reservoir each month (acft)
    SP(res,t) Spill Release through each reservoir each month (acft)

*State Variables    
    STR(res,t) Storage of each reservoir each month

*Objective function values
    TotalHP total hydropower generated across all reservoirs all year (MWhr)
    TotalLBShort volume of water shortage in the lower basin at the end of the year (acft)

Positive Variables PR(res,t), SP(res,t), STR(res,t);

*4. Define the equations
EQUATIONS
*Objective functions
HPObj hydropower objective function 
LBObj lowerbasin water delivery objective function

*Hydropower constraints
ResMassBalance(res,t) mass balance equation for reservoirs
InitResMassBalance(res,t) mass balance equation for first month
LPMassBalance(t) mass balance equation for LP that includes upper reservoir releases
InitLPMassBalance(t) mass balance equation for LP for first month
MinSTREQ(res,t) minimum storage constraint equation for all reservoirs
MaxPREQ(res,t) constraint equation on power release volumes based on turbine capacity
;


HPObj..      TotalHP =E= Sum((res,t), powerrate(res)*PR(res,t));
LBObj..      TotalLBShort =E= LBDelivery - Sum(t, PR("LakePowell", t) + SP("LakePowell", t));

ResMassBalance(res,t)$(ord(res)<=3 and ord(t) > 1)..    STR(res,t) - STR(res, t-1) =E= low_inflow(res,t) - PR(res,t)- SP(res,t) - evaprate(res); 
InitResMassBalance(res,t)$(ord(res)<=3 and ord(t) = 1)..    STR(res,t) - initstorage(res) =E= low_inflow(res,t) - PR(res,t)- SP(res,t) - evaprate(res);
LPMassBalance(t)$(ord(t) > 1)..      STR("LakePowell",t) - STR("LakePowell",t-1) =E= low_inflow("LakePowell",t) - PR("LakePowell",t) - SP("LakePowell",t) - evaprate("LakePowell") + sum(res$(ord(res) <= 3), PR(res,t) + SP(res,t));         
InitLPMassBalance(t)$(ord(t) = 1)..      STR("LakePowell",t) - initstorage("LakePowell") =E= low_inflow("LakePowell",t) - PR("LakePowell",t) - SP("LakePowell",t) - evaprate("LakePowell") + sum(res$(ord(res) <= 3), PR(res,t) + SP(res,t));

MinSTREQ(res,t)..           STR(res,t) =G= minSTR(res);
MaxPREQ(res,t)..            PR(res,t) =L= maxPR(res);

Model lowflowHP cuurently only acccounts for hydropower and the low flow scenario /ALL/;

Solve lowflowHP USING LP Maximizing TotalHP;







