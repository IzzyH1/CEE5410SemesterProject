$ontext
CEE 6410 - Native Fish / Reservoir Operations Model
Based on the supplied UpResReleaseforPowell.gms file.

IMPORTANT MODEL LIMITATIONS
1. This is a monthly LP. It cannot represent a 1- to 7-day spring pulse
   or a daily ramp-down schedule exactly.
2. The published Flaming Gorge operating information describes both
   dam releases and downstream Green River gage targets. They are not
   interchangeable. This model uses the documented 900-cfs winter
   dam-release reference and a one-day 4,600-cfs dam-release pulse
   equivalent as a monthly volume proxy.
3. The one-day pulse is represented as additional volume above the
   900-cfs monthly baseflow. The model cannot choose the actual day.
4. The 900-cfs baseflow benefit outside the documented winter period,
   the monthly ramping proxy, and the habitat-score weights are
   transparent modeling assumptions, not calibrated biological
   response coefficients.
5. Fish parameters are applied only to Flaming Gorge / Green River.
   The supplied files do not contain reach-specific native-fish flow
   requirements for Navajo or Blue Mesa.
6. AnnualInflowAll.xlsx contains annual historical inflow values, not
   monthly time series. The original monthly low/high inflow tables
   are retained below so that the model remains internally consistent.

Units:
- Storage, inflows, turbine releases, spill releases: acre-feet (ac-ft)
- Average flow: cubic feet per second (cfs)
- Hydropower: megawatt-hours (MWh)
- Fish objective: relative habitat-flow score (not a population estimate)
$offtext


* -------------------------------------------------------------------
* 1. SETS
* -------------------------------------------------------------------

SETS
    res          reservoirs
                 / FlamingGorge, Navajo, BlueMesa, LakePowell /
    t            months
                 / 1*12 /
    Spring(t)    spring pulse months
                 / 5, 6 /
    Winter(t)    documented winter baseflow months
                 / 1, 2, 3, 11, 12 /
    Ramping(t)   summer/fall monthly ramping proxy months
                 / 7, 8, 9, 10 /
    FishRes(res) reservoir with directly supported razorback sucker
                 / FlamingGorge /;


* -------------------------------------------------------------------
* 2. MONTHLY INFLOW DATA FROM THE ORIGINAL GAMS FILE
*    Values are acre-feet.
* -------------------------------------------------------------------

TABLE low_inflow(res,t) low inflow scenario (ac-ft)
                 1       2       3       4       5       6       7       8       9       10      11      12
FlamingGorge   35000   39000   29000   11000   13000   32000   42000   68000   147000  79000   23000   17000
Navajo         50000   31000   21000    9000   11000   34000   63000  103000    76000  13000   10000   12000
BlueMesa       29000   20000   16000    7000    7000   12000   26000   96000   117000  42000   23000   15000
LakePowell    400000  350000  250000  104000  113000  190000  316000  768000   993000 316000  135000  135000;

TABLE high_inflow(res,t) high inflow scenario (ac-ft)
                 1       2       3       4       5       6       7       8       9       10      11      12
FlamingGorge   35000   39000   29000   53000   63000  152000  203000  324000   700000 375000  112000   81000
Navajo         50000   31000   21000   46000   55000  171000  319000  524000   387000  68000   52000   59000
BlueMesa       29000   20000   16000   26000   24000   45000   95000  353000   430000 155000   83000   55000
LakePowell    400000  350000  250000  477000  518000  871000 1451000 3525000  4562000 1451000  622000  622000;


PARAMETERS
    selectedInflow(res,t) selected monthly inflow scenario (ac-ft)
    daysInMonth(t)        number of days in each month
    initStorage(res)      initial reservoir storage (ac-ft)
    evapRate(res)         monthly evaporation loss (ac-ft/month)
    powerRate(res)        hydropower generated per ac-ft (MWh/ac-ft)
    minStorage(res)       minimum allowed storage (ac-ft)
    maxPowerRelease(res)  maximum monthly turbine release (ac-ft)
    baseFlowVolume(FishRes,t)
                           900-cfs monthly baseflow equivalent (ac-ft)
    springPulseWidth(FishRes,t)
                           maximum pulse volume available in each spring month (ac-ft)
    springPulseTarget(FishRes)
                           total one-day spring pulse-equivalent volume (ac-ft)
    minFishFlowVolume(FishRes,t)
                           minimum winter fish flow volume (ac-ft)
    baseSlope(FishRes,t)  relative baseflow benefit per ac-ft
    springSlope(FishRes,t)
                           relative spring-pulse benefit per ac-ft
    excessSlope(FishRes,t)
                           relative penalty for excess release per ac-ft;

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

initStorage(res) /
    FlamingGorge 2580000
    Navajo        807000
    BlueMesa      178000
    LakePowell   5140000
/;

evapRate(res) /
    FlamingGorge  6411
    Navajo         676
    BlueMesa      2010
    LakePowell   22560
/;

powerRate(res) /
    FlamingGorge 0.376
    Navajo       0.369
    BlueMesa     0.256
    LakePowell   0.437
/;

minStorage(res) /
    FlamingGorge  193012
    Navajo        662000
    BlueMesa       88046
    LakePowell   3830076
/;

maxPowerRelease(res) /
    FlamingGorge  295793
    Navajo          3327
    BlueMesa      247104
    LakePowell   2212700
/;


* -------------------------------------------------------------------
* 3. FISH-FLOW PARAMETERIZATION
* -------------------------------------------------------------------

SCALARS
    lowerBasinDelivery  annual desired Lake Powell release (ac-ft)
                        / 7480000 /
    winterBaseCFS       winter baseflow reference at Flaming Gorge (cfs)
                        / 900 /
    springPulseCFS      documented Flaming Gorge powerplant release (cfs)
                        / 4600 /
    springPulseDays     one-day pulse proxy (days)
                        / 1 /
    monthlyDropLimitCFS monthly-average flow drop screening limit (cfs)
                        / 2000 /
    acreFtPerCFSday     conversion from cfs-day to acre-feet
                        / 1.983471074 /;

* Convert the 900-cfs monthly reference into an ac-ft/month volume.
* The same baseflow segment is used throughout the year as a stated
* modeling assumption; the directly documented 900-cfs winter reference
* is enforced as a hard minimum only in Nov-Mar and Jan-Mar.
baseFlowVolume('FlamingGorge',t) =
    winterBaseCFS * daysInMonth(t) * acreFtPerCFSday;

* A one-day 4,600-cfs release pulse is represented as the additional
* volume above the 900-cfs baseflow for one day.
springPulseWidth('FlamingGorge',t) = 0;
springPulseWidth('FlamingGorge','5') =
    (springPulseCFS - winterBaseCFS)
    * springPulseDays * acreFtPerCFSday;
springPulseWidth('FlamingGorge','6') =
    (springPulseCFS - winterBaseCFS)
    * springPulseDays * acreFtPerCFSday;

springPulseTarget('FlamingGorge') =
    (springPulseCFS - winterBaseCFS)
    * springPulseDays * acreFtPerCFSday;

* Enforce the 900-cfs reference only during the documented winter period.
minFishFlowVolume('FlamingGorge',t) = 0;
minFishFlowVolume('FlamingGorge',t)$Winter(t) =
    baseFlowVolume('FlamingGorge',t);

* Relative piecewise-linear scores. These are normalized preference
* weights, NOT measured biological coefficients.
baseSlope('FlamingGorge',t) = 1.0;
springSlope('FlamingGorge',t) = 0.5;
excessSlope('FlamingGorge',t) = -1.0;


* -------------------------------------------------------------------
* 4. DECISION VARIABLES
* -------------------------------------------------------------------

POSITIVE VARIABLES
    PR(res,t)              turbine release (ac-ft)
    SP(res,t)              bypass / spill release (ac-ft)
    STR(res,t)             end-of-month storage (ac-ft)
    ReleaseTotal(res,t)    total reservoir release (ac-ft)
    AvgFishFlow(FishRes,t) average monthly Flaming Gorge release (cfs)
    BaseRelease(FishRes,t)
                           baseflow segment (ac-ft)
    SpringRelease(FishRes,t)
                           spring pulse segment (ac-ft)
    ExcessRelease(FishRes,t)
                           excess release segment (ac-ft);

VARIABLES
    TotalHP                total annual hydropower (MWh)
    TotalLBShort           lower basin delivery difference (ac-ft)
    ZFish                  native-fish relative habitat-flow score;


* -------------------------------------------------------------------
* 5. EQUATIONS
* -------------------------------------------------------------------

EQUATIONS
    HPObjective
    LowerBasinAccounting
    TotalReleaseDefinition(res,t)
    UpstreamMassBalance(res,t)
    InitialUpstreamMassBalance(res,t)
    PowellMassBalance(t)
    InitialPowellMassBalance(t)
    MinimumStorage(res,t)
    MaximumTurbineRelease(res,t)
    AverageFishFlowDefinition(FishRes,t)
    FishReleaseSegments(FishRes,t)
    BaseflowSegmentLimit(FishRes,t)
    SpringSegmentLimit(FishRes,t)
    MinimumWinterFishFlow(FishRes,t)
    SpringPulseMinimum(FishRes)
    SpringPulseMaximum(FishRes)
    MonthlySummerFallRamping(FishRes,t)
    FishObjective;


* Existing hydropower objective.
HPObjective..
    TotalHP =E= SUM((res,t), powerRate(res) * PR(res,t));

* Retains the original lower-basin accounting equation.
* It reports the difference from the desired annual delivery; it is
* not an imposed delivery constraint in this version.
LowerBasinAccounting..
    TotalLBShort =E= lowerBasinDelivery
        - SUM(t, PR('LakePowell',t) + SP('LakePowell',t));

TotalReleaseDefinition(res,t)..
    ReleaseTotal(res,t) =E= PR(res,t) + SP(res,t);

UpstreamMassBalance(res,t)$(ORD(res) LE 3 AND ORD(t) GT 1)..
    STR(res,t) - STR(res,t-1) =E=
        selectedInflow(res,t)
        - ReleaseTotal(res,t)
        - evapRate(res);

InitialUpstreamMassBalance(res,t)$(ORD(res) LE 3 AND ORD(t) EQ 1)..
    STR(res,t) - initStorage(res) =E=
        selectedInflow(res,t)
        - ReleaseTotal(res,t)
        - evapRate(res);

PowellMassBalance(t)$(ORD(t) GT 1)..
    STR('LakePowell',t) - STR('LakePowell',t-1) =E=
        selectedInflow('LakePowell',t)
        - ReleaseTotal('LakePowell',t)
        - evapRate('LakePowell')
        + SUM(res$(ORD(res) LE 3), ReleaseTotal(res,t));

InitialPowellMassBalance(t)$(ORD(t) EQ 1)..
    STR('LakePowell',t) - initStorage('LakePowell') =E=
        selectedInflow('LakePowell',t)
        - ReleaseTotal('LakePowell',t)
        - evapRate('LakePowell')
        + SUM(res$(ORD(res) LE 3), ReleaseTotal(res,t));

MinimumStorage(res,t)..
    STR(res,t) =G= minStorage(res);

MaximumTurbineRelease(res,t)..
    PR(res,t) =L= maxPowerRelease(res);

AverageFishFlowDefinition(FishRes,t)..
    AvgFishFlow(FishRes,t) =E=
        ReleaseTotal(FishRes,t) * 43560
        / (daysInMonth(t) * 86400);

FishReleaseSegments(FishRes,t)..
    ReleaseTotal(FishRes,t) =E=
        BaseRelease(FishRes,t)
        + SpringRelease(FishRes,t)
        + ExcessRelease(FishRes,t);

BaseflowSegmentLimit(FishRes,t)..
    BaseRelease(FishRes,t) =L= baseFlowVolume(FishRes,t);

SpringSegmentLimit(FishRes,t)..
    SpringRelease(FishRes,t) =L= springPulseWidth(FishRes,t);

MinimumWinterFishFlow(FishRes,t)$Winter(t)..
    ReleaseTotal(FishRes,t) =G= minFishFlowVolume(FishRes,t);

* The monthly model requires one total one-day pulse-equivalent volume
* across May and June. It does not prescribe the actual pulse date.
SpringPulseMinimum(FishRes)..
    SUM(Spring, SpringRelease(FishRes,Spring)) =G=
        springPulseTarget(FishRes);

SpringPulseMaximum(FishRes)..
    SUM(Spring, SpringRelease(FishRes,Spring)) =L=
        springPulseTarget(FishRes);

* Monthly screening proxy only. This is NOT equivalent to the published
* 2,000-cfs-per-day operational ramp-down rule.
MonthlySummerFallRamping(FishRes,t)$Ramping(t)..
    AvgFishFlow(FishRes,t) =G=
        AvgFishFlow(FishRes,t-1) - monthlyDropLimitCFS;

* Piecewise-linear fish objective: baseflow benefit, spring-pulse
* benefit, and penalty for releases beyond those segments.
FishObjective..
    ZFish =E=
        SUM((FishRes,t),
            baseSlope(FishRes,t) * BaseRelease(FishRes,t)
          + springSlope(FishRes,t) * SpringRelease(FishRes,t)
          + excessSlope(FishRes,t) * ExcessRelease(FishRes,t)
        );


* -------------------------------------------------------------------
* 6. MODELS AND SOLVES
* -------------------------------------------------------------------

MODEL NativeFishModel / ALL /;
MODEL HydropowerModel / ALL /;

* LOW-INFLOW RUN: fish objective and hydropower objective are solved
* separately so the tradeoff can be compared without arbitrary weights.
selectedInflow(res,t) = low_inflow(res,t);

SOLVE NativeFishModel USING LP MAXIMIZING ZFish;

DISPLAY ZFish.l, TotalHP.l, TotalLBShort.l,
        PR.l, SP.l, ReleaseTotal.l, STR.l,
        AvgFishFlow.l, BaseRelease.l, SpringRelease.l,
        ExcessRelease.l;

SOLVE HydropowerModel USING LP MAXIMIZING TotalHP;

DISPLAY TotalHP.l, ZFish.l, TotalLBShort.l,
        PR.l, SP.l, ReleaseTotal.l, STR.l,
        AvgFishFlow.l;

* HIGH-INFLOW RUNS: reset inflows and solve both objectives again.
selectedInflow(res,t) = high_inflow(res,t);

SOLVE NativeFishModel USING LP MAXIMIZING ZFish;

DISPLAY ZFish.l, TotalHP.l, TotalLBShort.l,
        PR.l, SP.l, ReleaseTotal.l, STR.l,
        AvgFishFlow.l, BaseRelease.l, SpringRelease.l,
        ExcessRelease.l;

SOLVE HydropowerModel USING LP MAXIMIZING TotalHP;

DISPLAY TotalHP.l, ZFish.l, TotalLBShort.l,
        PR.l, SP.l, ReleaseTotal.l, STR.l,
        AvgFishFlow.l;
