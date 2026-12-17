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
     
    Spring(t)    spring pulse months
                 / 5, 6 /
    Winter(t)    documented winter baseflow months
                 / 1, 2, 3, 11, 12 /
    Ramping(t)   summer and fall monthly ramping proxy months
                 / 7, 8, 9, 10 /
    FishRes(res) reservoir with directly supported razorback sucker
                 / FlamingGorge /
  

    run optimization solution run /HPmax, LBmax, Fishmax, Mid1, Mid2/
    obj objectives /HP, LB, Fish/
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
*For HP    
    initstorage(res) initial storage of each reservoir based on storage as of 08-31-2026 (acft)
        /FlamingGorge 2580000, Navajo 807000, BlueMesa 178000, LakePowell 5140000/
    evaprate(res) evaporation rate of each reservoir approximated by dividing 2024 consumptive uses and losses evap by 12 (acft per month)
        /FlamingGorge 6411, Navajo 676, BlueMesa 2010, LakePowell 22560/
    powerrate(res) rate of power generated per water released through turbines (MWhr per acft)
        /FlamingGorge 0.376, Navajo 0.369, BlueMesa 0.256, LakePowell 0.437/
    minSTR(res) minimum allowed storage of each reservoir- minimum power storage *1.1 (Navajo is based on NIIP elevation) (acft)
        /FlamingGorge 193012, Navajo 662000, BlueMesa 80046, LakePowell 3830076/
    maxPR(res) maximum monthly power release for each reservoir (acft)
        /FlamingGorge 295793, Navajo 3327, BlueMesa 247104, LakePowell 2212700/
 
*For Fish
    baseFlowVolume(FishRes,t) 900-cfs monthly baseflow equivalent (ac-ft)
*    springPulseWidth(FishRes,t) maximum pulse volume available in each spring month (ac-ft)
*    springPulseTarget(FishRes) total one-day spring pulse-equivalent volume (ac-ft)
    minFishFlowVolume(FishRes,t) minimum winter fish flow volume (ac-ft)
    baseSlope(FishRes,t)  relative baseflow benefit per ac-ft
*    springSlope(FishRes,t) relative spring-pulse benefit per ac-ft
    excessSlope(FishRes,t) relative penalty for excess release per ac-ft
    daysInMonth(t)
    
*For multiobjective formulation
    LBTarget target lower basin deliver for LB objective turned constraint (acft) /7480000/
    FishTarget target fish suitibility for Fish objective turned constraint /0/
    Results(run,obj) objective function values for each run
    TotalReleaseResults(run, res, t) total release from each reservoir each month each run
    STRResults(run, res, t) storage of each reservoir each month for each run (acft)
    LBActive binary switch for whether LBTarget is a constraint or not (1=yes 0=no )
    FishActive binary switch for whether FishTarget is a constraint or not (1=yes 0=no);

daysInMonth(t) = 30;
daysInMonth('1') = 31;
daysInMonth('2') = 28;
daysInMonth('3') = 31;
daysInMonth('4') = 30;
daysInMonth('5') = 31;
daysInMonth('6') = 30;
daysInMonth('7') = 31;
daysInMonth('8') = 31;
daysInMonth('9') = 30;
daysInMonth('10') = 31;
daysInMonth('11') = 30;
daysInMonth('12') = 31;
    

Scalars
    winterBaseCFS       winter baseflow reference at Flaming Gorge (cfs) / 900 /
*    springPulseCFS      documented Flaming Gorge powerplant release (cfs)/ 4600 /
*    springPulseDays     one-day pulse proxy (days)/ 1 /
    monthlyDropLimitCFS monthly-average flow drop screening limit (cfs)/ 2000 /
    acreFtPerCFSday     conversion from cfs-day to acre-feet/ 1.983471074 /;

* Convert the 900-cfs monthly reference into an ac-ft/month volume.
* The same baseflow segment is used throughout the year as a stated
* modeling assumption; the directly documented 900-cfs winter reference
* is enforced as a hard minimum only in Nov-Mar and Jan-Mar.

baseFlowVolume('FlamingGorge',t) =
    winterBaseCFS * daysInMonth(t) * acreFtPerCFSday;

* A one-day 4,600-cfs release pulse is represented as the additional
* volume above the 900-cfs baseflow for one day.
*springPulseWidth('FlamingGorge',t) = 0;
*springPulseWidth('FlamingGorge','5') =
*    (springPulseCFS - winterBaseCFS)
*    * springPulseDays * acreFtPerCFSday;
*springPulseWidth('FlamingGorge','6') =
*    (springPulseCFS - winterBaseCFS)
*    * springPulseDays * acreFtPerCFSday;

*springPulseTarget('FlamingGorge') =
*    (springPulseCFS - winterBaseCFS)
*    * springPulseDays * acreFtPerCFSday;

* Enforce the 900-cfs reference only during the documented winter period.
minFishFlowVolume('FlamingGorge',t) = 0;
minFishFlowVolume('FlamingGorge',t)$Winter(t) =
    baseFlowVolume('FlamingGorge',t);

* Relative piecewise-linear scores. These are normalized preference
* weights, NOT measured biological coefficients.
baseSlope('FlamingGorge',t) = 1.0;
*springSlope('FlamingGorge',t) = 0.5;
excessSlope('FlamingGorge',t) = -1.0;

VARIABLES
*Decision Variables    
    PR(res,t) Power Release through each reservoir each month (acft)
    SP(res,t) Spill Release through each reservoir each month (acft)
    TotalRelease(res,t)    total reservoir release (ac-ft)

*State Variables    
    STR(res,t) Storage of each reservoir each month
    inflow(res,t) unregulated inflow to each reservoir each month
    AvgFishFlow(FishRes,t) average monthly Flaming Gorge release (cfs)
    BaseRelease(FishRes,t) baseflow segment (ac-ft)
*    SpringRelease(FishRes,t) spring pulse segment (ac-ft)
    ExcessRelease(FishRes,t) excess release segment (ac-ft)
    
*Objective function values
    TotalHP total hydropower generated across all reservoirs all year (MWhr)
    TotalLBDelivery total delivery to the lower basin (acft)
    ZFish                  native-fish relative habitat-flow score;

Positive Variables PR(res,t), SP(res,t), STR(res,t), AvgFishFlow(FishRes,t), BaseRelease(FishRes, t), SpringRelease(FishRes, t), ExcessRelease(FishRes, t);


*4. Define the equations
EQUATIONS
*Objective functions
HPObj hydropower objective function 
LBObj lowerbasin water delivery objective function
FishObj fish habitat suitability objective function

*Hydropower constraints
FlowtoUse(res,t) sets which inflow scenario to use in the model (low or high)
ResMassBalance(res,t) mass balance equation for reservoirs
InitResMassBalance(res,t) mass balance equation for first month
LPMassBalance(t) mass balance equation for LP that includes upper reservoir releases
InitLPMassBalance(t) mass balance equation for LP for first month
MinSTREQ(res,t) minimum storage constraint equation for all reservoirs
MaxPREQ(res,t) constraint equation on power release volumes based on turbine capacity

*Fish constraints
AverageFishFlowDefinition(FishRes,t)
FishReleaseSegments(FishRes,t)
BaseflowSegmentLimit(FishRes,t)
SpringSegmentLimit(FishRes,t)
MinimumWinterFishFlow(FishRes,t)
*SpringPulseMinimum(FishRes)
*SpringPulseMaximum(FishRes)
MonthlySummerFallRamping(FishRes,t)
TotalReleaseDefinition(res,t)
    

*For multiobjective analysis
LBConstraint lower basin objective function set as constraint
FishConstraint fish habitat suitability objective function set as constraint;

*This is the control for which flow scenarion is used 
FlowtoUse(res,t)..     inflow(res,t) =E= low_inflow(res,t);


HPObj..      TotalHP =E= Sum((res,t), powerrate(res)*PR(res,t));
LBObj..      TotalLBDelivery =E= Sum(t, PR("LakePowell", t) + SP("LakePowell", t));
* Piecewise-linear fish objective: baseflow benefit, spring-pulse
* benefit, and penalty for releases beyond those segments.
FishObj..    ZFish =E= SUM((FishRes,t), baseSlope(FishRes,t) * BaseRelease(FishRes,t)  + excessSlope(FishRes,t) * ExcessRelease(FishRes,t));

*Hydropower constraints
ResMassBalance(res,t)$(ord(res)<=3 and ord(t) > 1)..    STR(res,t) - STR(res, t-1) =E= inflow(res,t) - PR(res,t)- SP(res,t) - evaprate(res); 
InitResMassBalance(res,t)$(ord(res)<=3 and ord(t) = 1)..    STR(res,t) - initstorage(res) =E= inflow(res,t) - PR(res,t)- SP(res,t) - evaprate(res);
LPMassBalance(t)$(ord(t) > 1)..      STR("LakePowell",t) - STR("LakePowell",t-1) =E= inflow("LakePowell",t) - PR("LakePowell",t) - SP("LakePowell",t) - evaprate("LakePowell") + sum(res$(ord(res) <= 3), PR(res,t) + SP(res,t));         
InitLPMassBalance(t)$(ord(t) = 1)..      STR("LakePowell",t) - initstorage("LakePowell") =E= inflow("LakePowell",t) - PR("LakePowell",t) - SP("LakePowell",t) - evaprate("LakePowell") + sum(res$(ord(res) <= 3), PR(res,t) + SP(res,t));
MinSTREQ(res,t)..           STR(res,t) =G= minSTR(res);
MaxPREQ(res,t)..            PR(res,t) =L= maxPR(res);

*Fish Constraints
TotalReleaseDefinition(res,t)..   TotalRelease(res,t) =E= PR(res,t) + SP(res,t);
AverageFishFlowDefinition(FishRes,t).. AvgFishFlow(FishRes,t) =E= TotalRelease(FishRes,t) * 43560/ (daysInMonth(t) * 86400);

FishReleaseSegments(FishRes,t)..    TotalRelease(FishRes,t) =E=BaseRelease(FishRes,t) + SpringRelease(FishRes,t) + ExcessRelease(FishRes,t);

BaseflowSegmentLimit(FishRes,t)..   BaseRelease(FishRes,t) =L= baseFlowVolume(FishRes,t);

*SpringSegmentLimit(FishRes,t)..     SpringRelease(FishRes,t) =L= springPulseWidth(FishRes,t);

MinimumWinterFishFlow(FishRes,t)$Winter(t)..    TotalRelease(FishRes,t) =G= minFishFlowVolume(FishRes,t);

* The monthly model requires one total one-day pulse-equivalent volume
* across May and June. It does not prescribe the actual pulse date.
*SpringPulseMinimum(FishRes)..   SUM(Spring, SpringRelease(FishRes,Spring)) =G= springPulseTarget(FishRes);

*SpringPulseMaximum(FishRes)..   SUM(Spring, SpringRelease(FishRes,Spring)) =L= springPulseTarget(FishRes);

* Monthly screening proxy only. This is NOT equivalent to the published
* 2,000-cfs-per-day operational ramp-down rule.
MonthlySummerFallRamping(FishRes,t)$Ramping(t)..    AvgFishFlow(FishRes,t) =G= AvgFishFlow(FishRes,t-1) - monthlyDropLimitCFS;

*Multiobjective controls        
LBConstraint..              TotalLBDelivery =G= LBTarget*LBActive;
FishConstraint..            ZFish =G= FishTarget*FishActive;

Model UpperInitUnitsOP
                /FlowtoUse,
                 HPObj,
                 LBObj,
                 FishObj,
                 ResMassBalance,
                 InitResMassBalance,
                 LPMassBalance,
                 InitLPMassBalance,
                 MinSTREQ,
                 MaxPREQ,
                 LBConstraint,
                 FishConstraint,
                 AverageFishFlowDefinition,
                 FishReleaseSegments,
                 BaseflowSegmentLimit,
*                 SpringSegmentLimit,
                 MinimumWinterFishFlow,
*                 SpringPulseMinimum,
*                 SpringPulseMaximum,
                 MonthlySummerFallRamping,
                 TotalReleaseDefinition/;


*Maximizes HP
LBActive = 0;
FishActive = 0;

Solve UpperInitUnitsOP USING LP Maximizing TotalHP;
DISPLAY UpperInitUnitsOP.modelstat;
DISPLAY UpperInitUnitsOP.solvestat;

Results("HPmax","HP") = TotalHP.l;
Results("HPmax","LB") = TotalLBDelivery.l;
Results("HPmax", "Fish") = ZFish.l;

TotalReleaseResults("HPmax", res, t) = TotalRelease.l(res,t);
STRResults("HPmax",res,t) = STR.l(res,t);


* Maximizes LB
Solve UpperInitUnitsOP USING LP Maximizing TotalLBDelivery;
DISPLAY UpperInitUnitsOP.modelstat;
DISPLAY UpperInitUnitsOP.solvestat;

Results("LBmax","HP") = TotalHP.l;
Results("LBmax","LB") = TotalLBDelivery.l;
Results("LBmax", "Fish") = ZFish.l;

TotalReleaseResults("LBmax", res, t) = TotalRelease.l(res,t);
STRResults("LBmax",res,t) = STR.l(res,t);


*Maximizes Fish
Solve UpperInitUnitsOP USING LP Maximizing ZFish;
DISPLAY UpperInitUnitsOP.modelstat;
DISPLAY UpperInitUnitsOP.solvestat;

Results("Fishmax","HP") = TotalHP.l;
Results("Fishmax","LB") = TotalLBDelivery.l;
Results("Fishmax", "Fish") = ZFish.l;

TotalReleaseResults("Fishmax", res, t) = TotalRelease.l(res,t);
STRResults("Fishmax",res,t) = STR.l(res,t);


*Intermediate values
LBTarget = Results("HPmax","LB")
         + 0.3333 *
         (Results("LBmax","LB")
         - Results("HPmax","LB"));

FishTarget = Results("HPmax", "Fish")
            + 0.3333 *
            (Results("Fishmax", "Fish")
            -Results("HPmax", "Fish"));

LBActive = 1;
FishActive = 1;

*Intermediate run 1
Solve UpperInitUnitsOP USING LP Maximizing TotalHP;
DISPLAY UpperInitUnitsOP.modelstat;
DISPLAY UpperInitUnitsOP.solvestat;

Results("Mid1","HP") = TotalHP.l;
Results("Mid1","LB") = TotalLBDelivery.l;
Results("Mid1", "Fish") = ZFish.l;

TotalReleaseResults("Mid1", res, t) = TotalRelease.l(res,t);
STRResults("LBmax",res,t) = STR.l(res,t);
STRResults("Mid1",res,t) = STR.l(res,t);


*Intermediate run 2
LBTarget = Results("HPmax","LB")
         + 0.6667 *
         (Results("LBmax","LB")
         - Results("HPmax","LB"));

FishTarget = Results("HPmax", "Fish")
            + 0.6667 *
            (Results("Fishmax", "Fish")
            -Results("HPmax", "Fish"));

Solve UpperInitUnitsOP USING LP Maximizing TotalHP;
DISPLAY UpperInitUnitsOP.modelstat;
DISPLAY UpperInitUnitsOP.solvestat;

Results("Mid2","HP") = TotalHP.l;
Results("Mid2","LB") = TotalLBDelivery.l;
Results("Mid2", "Fish") = ZFish.l;

TotalReleaseResults("Mid2", res, t) = TotalRelease.l(res,t);
STRResults("Mid2",res,t) = STR.l(res,t);

DISPLAY Results;
Display TotalReleaseResults;
DISPLAY STRResults;


*Exports results to a Gdx File
EXECUTE_UNLOAD 'Hydropower_Results.gdx',
    Results,
    TotalReleaseResults,
    STRResults;

*Export GDX data to Excel
EXECUTE 'gdxxrw.exe Hydropower_Results.gdx output=Hydropower_Results.xlsx par=Results rng=Objectives!A1 rdim=1 cdim=1';

EXECUTE 'gdxxrw.exe Hydropower_Results.gdx output=Hydropower_Results.xlsx par=TotalReleaseResults rng=TotalReleaseResults!A1';

EXECUTE 'gdxxrw.exe Hydropower_Results.gdx output=Hydropower_Results.xlsx par=STRResults rng=Storage!A1';







