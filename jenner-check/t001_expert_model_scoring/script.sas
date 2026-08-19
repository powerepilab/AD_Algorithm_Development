/* Adapted from "2. Apply new algorithms for dementia classifications_20241217.sas"
   (powerepilab/AD_Algorithm_Development), EXPERT MODEL section.

   Upstream reads restricted-access RAND HRS panel data via
   `libname rand 'F:\power\HRS\RAND_HRS\sasdata\2020(V2)'` and imports
   race/ethnicity-specific logistic-model coefficients from
   "Model Coefficients_2019_0311.xlsx" (sheet "Expert"). Neither the RAND HRS
   data nor the coefficients spreadsheet is redistributable, so this bundle
   substitutes:
     - a small inline `pred` dataset shaped like the one produced by the
       Extract script (10 synthetic respondents; fake hhid/pn, fake
       demographic/cognitive indicators) in place of the RAND HRS extract, and
     - one inline row of made-up coefficient values in place of the imported
       "Expert" sheet.

   The scoring formula (col1..col40 applied to the wave-98 variables), the
   race/ethnicity-specific probability cutoffs (0.27 / 0.32 / 0.46), and the
   PROC FREQ BY/WEIGHT/WHERE structure are copied unmodified from the
   original %fit macro. */

data pred;
	length hhid $6 pn $3 raceeth $12;
	input hhid $ pn $ NH_white NH_black Hispanic male LTHS LTHS_black LTHS_hisp
	      hrs_age70_98 hrs_age70sq_98 health_d2_98 adl_d_98 iadl_d_98 age_iadl_98
	      diab_98 socialeng_d_98 proxy_98 ser7_98 ser7_black_98 ser7_hisp_98
	      ser7_lths_98 ser7_health2_98 iword_98 dword_98 iword_health2_98
	      dword_health2_98 date_wrong_98 date_adl_98 name_wrong_98 name_black_98
	      name_hisp_98 name_adl_98 IQCODE5_i_98 pr_memsc5_i_98 jormsymp5_i_98
	      proxy_age_98 proxy_lths_98 proxy_health2_98 proxy_male_98 proxy_adl_98
	      proxy_iadl_98 hrs_wgt_98;
	if NH_white = 1 then raceeth = "1. NH_white";
	else if NH_black = 1 then raceeth = "2. NH_black";
	else if Hispanic = 1 then raceeth = "3. Hispanic";
	datalines;
1001 1 1 0 0 1 0 0 0  4  16 0 0 0 0.0 0 0 1 3 0 0 0 0.9 6 7 0 0.9 0 0.0 0 0 0 0.0 -1.0 -1.0 0.0 4.0 0 0 0 0 0 1350
1002 1 1 0 0 0 1 0 0 12 144 1 1 0 1.2 1 1 0 4 0 0 0 1.2 5 4 0 1.2 1 12.0 1 0 0 1.0 -2.0 -2.0 1.0 12.0 0 0 0 0 0 1120
1003 1 0 1 0 1 0 1 0  6  36 0 0 1 0.6 0 0 1 5 5 0 0 0.0 8 8 8 0.0 0 0.0 0 1 0 0.0 -0.5 -0.5 0.0 0.0 0 0 0 0 0  980
1004 1 0 1 0 0 0 1 0 20 400 1 0 0 1.0 0 1 0 2 2 0 0 1.0 3 3 0 1.0 1 20.0 1 1 0 1.0 -3.0 -3.0 1.0 20.0 1 1 1 0 1 1075
1005 1 0 0 1 1 0 0 1  9  81 0 0 0 0.0 0 0 0 4 0 4 0 0.0 7 6 0 0.0 0 0.0 0 0 1 0.0 -1.5 -1.5 0.0 0.0 0 0 0 0 0  910
1006 1 0 0 1 0 0 0 1 14 196 1 1 1 1.4 1 0 1 3 0 3 1 1.4 4 5 0 1.4 0 0.0 1 0 1 0.0 -2.5 -2.5 0.0 14.0 0 0 0 0 0  865
1007 1 1 0 0 1 1 0 0  2   4 0 0 0 0.0 0 0 0 5 0 0 0 0.9 6 7 0 0.9 0 0.0 0 0 0 0.0 -0.8 -0.8 0.0 2.0  0 0 0 0 0 1240
1008 1 1 0 0 0 1 0 0 18 324 1 1 1 1.8 0 1 1 2 0 0 0 1.8 3 2 0 1.8 1 18.0 1 0 0 1.0 -3.5 -3.5 1.0 18.0 1 0 0 1 0  735
1009 1 0 1 0 1 0 1 0 11 121 0 0 0 0.0 0 0 0 4 4 0 0 0.0 6 5 0 0.0 0 0.0 0 1 0 0.0 -1.2 -1.2 0.0 0.0 0 0 0 0 0 1005
1010 1 0 0 1 0 0 0 1 22 484 1 1 1 2.2 1 1 1 1 0 1 1 2.2 2 2 0 2.2 1 22.0 1 0 1 0.0 -3.8 -3.8 1.0 22.0 1 1 1 1 1  690
;
run;

proc sort data=pred; by raceeth; run;

/* Made-up coefficients standing in for the "Expert" sheet of
   Model Coefficients_2019_0311.xlsx (col1..col40, one row). */
data expert_coef;
	input col1-col40;
	datalines;
-2.1 0.05 0.001 -0.3 0.4 0.5 0.2 0.1 0.15 0.6 0.7 0.5 0.02 0.3 0.1 -0.4 0.08 0.05 0.05 0.03 0.2 -0.06 -0.05 0.1 0.1 0.5 0.05 0.4 0.3 0.2 0.3 -0.2 -0.15 0.1 0.02 0.05 0.02 0.1 0.4 0.3
;
run;

proc sql;
	create table fit_expert as
	select *
	from pred, expert_coef;
quit;

%macro fit (y);

title "Expert: year &y";
	data fit_expert; set fit_expert;

		expert_or_&y = exp(col1 + col2*hrs_age70_&y + col3*hrs_age70sq_&y  + col4*male + col5*NH_black + col6*hispanic + col7*LTHS + col8*LTHS_black + col9*LTHS_hisp
								 	+ col10*health_d2_&y + col11*adl_d_&y + col12*iadl_d_&y + col13*age_iadl_&y + col14*diab_&y + col15*socialeng_d_&y + col16*proxy_&y
									+ col17*ser7_&y + col18*ser7_black_&y + col19*ser7_hisp_&y + col20*ser7_lths_&y + col21*ser7_health2_&y
									+ col22*iword_&y + col23*dword_&y + col24*iword_health2_&y + col25*dword_health2_&y
									+ col26*date_wrong_&y + col27*date_adl_&y + col28*name_wrong_&y + col29*name_black_&y + col30*name_hisp_&y + col31*name_adl_&y
									+ col32*IQCODE5_i_&y + col33*pr_memsc5_i_&y + col34*jormsymp5_i_&y
									+ col35*proxy_age_&y + col36*proxy_lths_&y + col37*proxy_health2_&y + col38*proxy_male_&y + col39*proxy_adl_&y + col40*proxy_iadl_&y);
		expert_p_&y = expert_or_&y/(1+expert_or_&y);

		if NH_white = 1 then do;
			if expert_p_&y > 0.27 then expert_dem_&y = 1;
			else if expert_p_&y NE . then expert_dem_&y = 0;
		end;

		else if NH_black = 1 then do;
			if expert_p_&y > 0.32 then expert_dem_&y = 1;
			else if expert_p_&y NE . then expert_dem_&y = 0;
		end;

		else if Hispanic = 1 then do;
			if expert_p_&y > 0.46 then expert_dem_&y = 1;
			else if expert_p_&y NE . then expert_dem_&y = 0;
		end;

		label expert_p_&y = "Expert model predicted dementia probability, year &y";
		label expert_dem_&y = "Expert model dementia classification using race/ethnicity-specific cutoffs, year &y";

		proc freq;
			tables expert_dem_&y;
			by raceeth;
			where hrs_age70_&y ge 0;
			weight hrs_wgt_&y;
	run;

%mend;
%fit(98)
