/* Adapted from "2. Apply new algorithms for dementia classifications_20241217.sas"
   (powerepilab/AD_Algorithm_Development), HURD MODEL section (self-respondent
   sub-model, wave 98).

   Upstream reads the RAND HRS panel extract and imports the "Hurd_s" sheet of
   "Model Coefficients_2019_0311.xlsx" via PROC IMPORT + PROC TRANSPOSE.
   Neither is redistributable, so this bundle substitutes a small inline
   `pred`-shaped dataset (10 synthetic self-respondents) and one inline row
   of made-up coefficients in the transposed col1..col28 shape PROC TRANSPOSE
   would have produced. The PROBNORM() scoring formula and the
   proxy_98=0 gating are copied unmodified from the original %fit macro. */

data pred;
	length hhid $6 pn $3;
	input hhid $ pn $ proxy_98 hagecat75_98 hagecat80_98 hagecat85_98 hagecat90_98
	      HSGED GTHS female adl_98 iadl_98 adlch_98 iadlch_98 date_recall_98
	      bwc1_98 ser7_98 scis_98 cact_98 pres_98 iword_98 dword_98
	      date_recallch_98 bwc1ch_98 ser7ch_98 scisch_98 cactch_98 presch_98
	      iwordch_98 dwordch_98;
	datalines;
2001 1 0 1 0 0 0 0 1 1 0 0 0 -1 4 0 5 0 0 0 5 4 0 0 -1 0 -1 0 1 0
2002 1 0 0 1 0 0 1 0 0 0 1 1 0 3 0 3 1 0 0 7 3 0 0 0 0 -1 0 1 -1
2003 1 0 1 0 0 0 1 0 1 0 1 0 -1 2 0 4 0 0 0 7 5 0 0 0 -1 0 0 0 0
2004 1 0 0 0 1 0 0 0 0 0 0 1 1 3 0 4 0 0 0 6 6 0 -1 -1 0 0 0 0 1
2005 1 0 0 1 0 0 1 0 1 0 0 0 0 4 1 5 1 1 0 5 7 0 -1 -1 -1 -1 0 0 1
2006 1 0 1 0 0 0 0 0 1 0 1 -1 -1 4 1 4 0 1 1 5 6 -1 0 0 0 0 -1 -1 0
2007 1 0 0 0 0 0 0 1 0 0 1 0 1 2 0 4 1 0 0 5 7 -1 -1 0 0 -1 0 0 0
2008 1 0 0 1 0 0 1 0 0 0 1 1 0 4 0 4 1 1 1 8 6 -1 -1 -1 -1 0 -1 0 0
2009 1 0 1 0 0 0 0 1 0 0 0 -1 0 2 0 4 1 0 0 9 7 0 0 -1 0 0 -1 -1 -1
2010 1 0 0 0 1 0 1 0 1 1 1 -1 -1 2 1 4 0 0 0 5 7 0 -1 0 -1 0 0 0 -1
;
run;

/* Made-up coefficients standing in for the transposed "Hurd_s" sheet of
   Model Coefficients_2019_0311.xlsx. */
data hurd_s_coef;
	input col1-col28;
	datalines;
0.3 0.5 0.7 0.9 -0.2 -0.4 -0.1 0.15 0.2 -0.1 -0.1 -0.05 0.4 0.08 -0.05 -0.06 -0.07 -0.03 -0.04 -0.02 0.1 0.02 0.02 0.02 0.02 0.02 0.02 1.5
;
run;

proc sql;
	create table fit_hurd_s as
	select *
	from pred, hurd_s_coef;
quit;

%macro fit(y);

	data fit_hurd_s; set fit_hurd_s;

		if proxy_&y = 0 then hurd_p_s_&y = probnorm(col28 - (col1*hagecat75_&y + col2*hagecat80_&y + col3*hagecat85_&y + col4*hagecat90_&y
									+ col5*HSGED + col6*GTHS + col7*female + col8*adl_&y + col9*iadl_&y + col10*adlch_&y + col11*iadlch_&y
									+ col12*date_recall_&y + col13*bwc1_&y + col14*ser7_&y + col15*scis_&y + col16*cact_&y + col17*pres_&y + col18*iword_&y + col19*dword_&y
									+ col20*date_recallch_&y + col21*bwc1ch_&y + col22*ser7ch_&y + col23*scisch_&y + col24*cactch_&y + col25*presch_&y + col26*iwordch_&y + col27*dwordch_&y));

	proc means;
		var hurd_p_s_&y;
	run;

%mend;
%fit(98)
