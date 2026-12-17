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
     run optimization solution run /HPmax, LBmax, Mid1, Mid2/
     obj objectives /HP, LB/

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
        /FlamingGorge 295793, Navajo 3327, BlueMesa 247104, LakePowell 2212700/
    
*For multiobjective formulation
    LBTarget target lower basin deliver for LB objective turned constraint (acft) /7480000/
    Results(run,obj) objective function values for each run
    PRResults(run, res, t) power release at each reservoir each month for each run (acft)
    SPResults(run, res, t) spill release at each reservoir each month for each run (acft)
    STRResults(run, res, t) storage of each reservoir each month for each run (acft)
    LBActive binary switch for whether LBTarget is a constraint or not (1=yes 0=no );


VARIABLES
*Decision Variables    
    PR(res,t) Power Release through each reservoir each month (acft)
    SP(res,t) Spill Release through each reservoir each month (acft)

*State Variables    
    STR(res,t) Storage of each reservoir each month
    inflow(res,t) unregulated inflow to each reservoir each month
    
*Objective function values
    TotalHP total hydropower generated across all reservoirs all year (MWhr)
    TotalLBDelivery total delivery to the lower basin (acft);

Positive Variables PR(res,t), SP(res,t), STR(res,t);


*4. Define the equations
EQUATIONS
*Objective functions
HPObj hydropower objective function 
LBObj lowerbasin water delivery objective function

*Hydropower constraints
FlowtoUse(res,t) sets which inflow scenario to use in the model (low or high)
ResMassBalance(res,t) mass balance equation for reservoirs
InitResMassBalance(res,t) mass balance equation for first month
LPMassBalance(t) mass balance equation for LP that includes upper reservoir releases
InitLPMassBalance(t) mass balance equation for LP for first month
MinSTREQ(res,t) minimum storage constraint equation for all reservoirs
MaxPREQ(res,t) constraint equation on power release volumes based on turbine capacity


*For multiobjective analysis
LBConstraint lower basin objective function set as constraint
;

*This is the control for which flow scenarion is used 
FlowtoUse(res,t)..     inflow(res,t) =E= low_inflow(res,t);


HPObj..      TotalHP =E= Sum((res,t), powerrate(res)*PR(res,t));
LBObj..      TotalLBDelivery =E= Sum(t, PR("LakePowell", t) + SP("LakePowell", t));

ResMassBalance(res,t)$(ord(res)<=3 and ord(t) > 1)..    STR(res,t) - STR(res, t-1) =E= inflow(res,t) - PR(res,t)- SP(res,t) - evaprate(res); 
InitResMassBalance(res,t)$(ord(res)<=3 and ord(t) = 1)..    STR(res,t) - initstorage(res) =E= inflow(res,t) - PR(res,t)- SP(res,t) - evaprate(res);
LPMassBalance(t)$(ord(t) > 1)..      STR("LakePowell",t) - STR("LakePowell",t-1) =E= inflow("LakePowell",t) - PR("LakePowell",t) - SP("LakePowell",t) - evaprate("LakePowell") + sum(res$(ord(res) <= 3), PR(res,t) + SP(res,t));         
InitLPMassBalance(t)$(ord(t) = 1)..      STR("LakePowell",t) - initstorage("LakePowell") =E= inflow("LakePowell",t) - PR("LakePowell",t) - SP("LakePowell",t) - evaprate("LakePowell") + sum(res$(ord(res) <= 3), PR(res,t) + SP(res,t));

MinSTREQ(res,t)..           STR(res,t) =G= minSTR(res);
MaxPREQ(res,t)..            PR(res,t) =L= maxPR(res);

LBConstraint..              TotalLBDelivery =G= LBTarget*LBActive

Model UpperInitUnitsOP
                /FlowtoUse,
                 HPObj,
                 LBObj,
                 ResMassBalance,
                 InitResMassBalance,
                 LPMassBalance,
                 InitLPMassBalance,
                 MinSTREQ,
                 MaxPREQ,
                 LBConstraint/;


*Maximizes HP
LBActive = 0;

Solve UpperInitUnitsOP USING LP Maximizing TotalHP;

Results("HPmax","HP") = TotalHP.l;
Results("HPmax","LB") = TotalLBDelivery.l;

PRResults("HPmax",res,t) = PR.l(res,t);
SPResults("HPmax",res,t) = SP.l(res,t);
STRResults("HPmax",res,t) = STR.l(res,t);


* Maximizes LB
Solve UpperInitUnitsOP USING LP Maximizing TotalLBDelivery;

Results("LBmax","HP") = TotalHP.l;
Results("LBmax","LB") = TotalLBDelivery.l;

PRResults("LBmax",res,t) = PR.l(res,t);
SPResults("LBmax",res,t) = SP.l(res,t);
STRResults("LBmax",res,t) = STR.l(res,t);


*Intermediate values
LBTarget = Results("HPmax","LB")
         + 0.3333 *
         (Results("LBmax","LB")
         - Results("HPmax","LB"));

LBActive = 1;
*Intermediate run 1
Solve UpperInitUnitsOP USING LP Maximizing TotalHP;

Results("Mid1","HP") = TotalHP.l;
Results("Mid1","LB") = TotalLBDelivery.l;

PRResults("Mid1",res,t) = PR.l(res,t);
SPResults("Mid1",res,t) = SP.l(res,t);
STRResults("Mid1",res,t) = STR.l(res,t);


*Intermediate run 2
LBTarget = Results("HPmax","LB")
         + 0.6667 *
         (Results("LBmax","LB")
         - Results("HPmax","LB"));

Solve UpperInitUnitsOP USING LP Maximizing TotalHP;

Results("Mid2","HP") = TotalHP.l;
Results("Mid2","LB") = TotalLBDelivery.l;

PRResults("Mid2",res,t) = PR.l(res,t);
SPResults("Mid2",res,t) = SP.l(res,t);
STRResults("Mid2",res,t) = STR.l(res,t);



DISPLAY Results;
DISPLAY PRResults;
DISPLAY SPResults;
DISPLAY STRResults;







