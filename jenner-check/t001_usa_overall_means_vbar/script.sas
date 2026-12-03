libname data1 '.';

/* sample rows standing in for the two NCHSData.xlsx sheets (same columns) */
data data1.total_all_causes;
  infile datalines dsd truncover;
  length _113_Cause_Name $40 Cause_Name $30 State $20;
  input Year _113_Cause_Name $ Cause_Name $ State $ Deaths Age_adjusted_Death_Rate;
datalines;
2015,All Causes,All causes,United States,2712630,733.1
2016,All Causes,All causes,United States,2744248,728.8
2017,All Causes,All causes,United States,2813503,731.9
2015,All Causes,All causes,California,263845,615.1
2016,All Causes,All causes,California,268030,610.0
2017,All Causes,All causes,California,272980,606.2
2015,All Causes,All causes,Texas,193020,737.3
2016,All Causes,All causes,Texas,197180,732.9
2017,All Causes,All causes,Texas,202470,731.8
2015,All Causes,All causes,Florida,202850,700.0
2016,All Causes,All causes,Florida,207570,697.9
2017,All Causes,All causes,Florida,211150,692.5
;
run;

data data1.death_by_diseases;
  infile datalines dsd truncover;
  length _113_Cause_Name $40 Cause_Name $30 State $20;
  input Year _113_Cause_Name $ Cause_Name $ State $ Deaths Age_adjusted_Death_Rate;
datalines;
2016,Heart disease (I00-I09),Heart disease,United States,635260,165.5
2017,Heart disease (I00-I09),Heart disease,United States,647457,165.0
2016,Cancer (C00-C97),Cancer,United States,598038,155.8
2017,Cancer (C00-C97),Cancer,United States,599108,152.5
2016,Stroke (I60-I69),Stroke,United States,142142,37.3
2017,Stroke (I60-I69),Stroke,United States,146383,37.6
2016,Heart disease (I00-I09),Heart disease,California,62980,150.0
2017,Heart disease (I00-I09),Heart disease,California,64300,149.2
2016,Cancer (C00-C97),Cancer,California,60500,141.0
2017,Cancer (C00-C97),Cancer,California,61200,139.8
2016,Stroke (I60-I69),Stroke,California,15400,36.1
2017,Stroke (I60-I69),Stroke,California,15900,36.4
;
run;

/* Restructing the sas table and renaming/dropping columns */
data data1.total_all_cases;
	set data1.total_all_causes;
	label  _113_Cause_Name = 'Cause Name'
	  Cause_Name = 'Common Name';
	drop Age_adjusted_Death_Rate;
run;

proc contents data= data1.total_all_cases;
run;


/* Restructing the sas table and renaming/dropping columns for USA*/
data data1.total_deaths_usa_overall;
set data1.total_all_cases;
where State = 'United States';
run;

/* Restructing the sas OVERALL table and renaming/dropping columns for each state */
data data1.total_deaths_state_overall;
set data1.total_all_cases;
where State NE 'United States';
run;

/* Restructing the death_by_disease table by filtering out USA for each diseases */
data data1.deaths_usa_each_cause;
set data1.death_by_diseases;
where State = 'United States';
label  _113_Cause_Name = 'Cause Name'
	  Cause_Name = 'Common Name';
	drop Age_adjusted_Death_Rate;
run;

/* Restructing the death_by_disease table and renaming/dropping columns for each state (EXCEPT usa) */
data data1.deaths_each_state_cause;
set data1.death_by_diseases;
where State NE 'United States';
label  _113_Cause_Name = 'Cause Name'
	  Cause_Name = 'Common Name';
	drop Age_adjusted_Death_Rate;
run;

/* means procedure to analyze max, mean, avg cases in USA for last 20 years */
%let outpath = .;
ods pdf file =  "&outpath/USAOverallDeath.pdf" startpage=no;

ods noproctitle;
ods proclabel "Statistical Report of the above graph";
title 'Overall Statistical Report of USA from the period of 1997-2017';
proc means data= data1.total_deaths_usa_overall;
var Deaths;
run;
title;


/* Graph of Deaths by all causes in USA from 1999-2017 */
title "Deaths by all causes in USA from 1999-2017";
PROC SGPLOT DATA = data1.total_deaths_usa_overall noborder;
format Deaths COMMA8.;
vbar Year/ response=Deaths
datalabel dataskin=matte
baselineattrs=(thickness=0)
fillattrs=(color=red);
yaxis display=(noline noticks) grid;
run;
title;
ods pdf close;
