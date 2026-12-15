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
    inflow(res,t,scenario) unregulated inflow occuring monthly in all scenarios (acft)
        /low low_inflow(res,t), high high_inflow(res,t)/ 
    initstorage(res) initial storage of each reservoir based on storage as of 08-31-2026 (acft)
        /FlamingGorge 2580000, Navajo 807000, BlueMesa 178000, LakePowell 5140000/
    evaprate(res) evaporation rate of each reservoir approximated by dividing 2024 consumptive uses and losses evap by 12 (acft per month)
        /FlamingGorge 6411, Navajo 676, BlueMesa 2010, LakePowell 22560/
    powerrate(res) rate of power generated per water released through turbines (MWhr per acft)
        /FlamingGorge 0.376, Navajo 0.369, BlueMesa 0.256, LakePowell 0.437/
    minSTR(res) minimum allowed storage of each reservoir- minimum power storage *1.1 (Navajo is based on NIIP elevation) (acft)
        /FlamingGorge 193012, Navajo 662000, BlueMesa 88046, LakePowell 3830076/;

Scalars
    LBDelivery desired annual release from Lake Powell (acft) /7480000/
    ;




*3. Define the decision variables
VARIABLES
    PR(res,t) Power Release through each reservoir each month (acft)
    SP(res,t) Spill Release through each reservoir each month (acft)
    STR(res,t) Storage of each reservoir each month

Positive Variables X;

*4. Define the equations
EQUATIONS




