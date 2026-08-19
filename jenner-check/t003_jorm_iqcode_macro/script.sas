/* Adapted from "1. Extract variables for recommended models all HRS_20241217.sas"
   (powerepilab/AD_Algorithm_Development), the %jorm macro (Jorm IQCODE
   proxy-cognition score).

   Upstream calls %jorm against `raw.&raw`, a restricted-access raw HRS wave
   file reached through `libname raw 'F:\power\HRS\HRS data (raw)\SAS
   datasets'`, with 16-item HRS codebook variable lists (e.g. the 1998 wave's
   F1389-F1457 "better/worse/same" memory-change items). That raw file isn't
   redistributable, so this bundle keeps the %jorm macro definition byte-for-
   byte as written upstream and supplies:
     - a small `base` skeleton (hhid/pn only, standing in for the dataset
       %jorm merges into), and
     - a mock `work.wave98raw` dataset with 16 fake "better/worse/same"
       proxy-rated memory-change items plus one proxy-memory-rating item,
       shaped like the real-but-restricted raw wave file (values 1-9 using
       the same DK/RF/NotApplicable coding upstream documents in comments).

   The macro body, the ARRAY/DO-loop scoring logic, the DK/RF-count
   suppression rule (4+ missing items -> IQCODE set to missing), and the
   trailing PROC MEANS are unmodified from the original. */

data base;
	length hhid $6 pn $3;
	input hhid $ pn $;
	datalines;
3001 1
3002 1
3003 1
3004 1
3005 1
3006 1
3007 1
3008 1
;
run;

data wave98raw;
	length hhid $6 pn $3;
	input hhid $ pn $ prmem98
	      b1-b16
	      g1-g16
	      w1-w16;
	datalines;
3001 1 2 1 1 2 1 1 3 1 1 2 1 1 3 1 1 2 1 1 1 . 1 2 . 1 1 . 2 1 . 1 2 . 1 . . . . . 4 . . . . . 4 . . . .
3002 1 4 3 3 3 2 3 3 3 3 3 2 3 3 3 3 3 2 . . . . . . . . . . . . . . . . 5 4 4 . 4 4 4 4 4 . 4 5 4 4 5 .
3003 1 3 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .
3004 1 1 8 8 4 1 2 3 1 2 8 4 1 2 3 1 2 8 . . . 1 . . 1 . . . 2 . . 1 . . . . . . . 5 . . . . . . 4 . . .
3005 1 5 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 . . . . . . . . . . . . . . . .
3006 1 2 3 3 3 3 2 2 2 2 3 3 3 3 2 2 2 3 . . . . . . . . . . . . . . . . 4 4 5 5 . . . . 4 4 5 4 . . . 4
3007 1 3 4 4 4 4 4 4 4 4 4 4 4 4 4 4 4 4 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .
3008 1 4 1 1 2 1 1 1 2 1 1 1 2 1 1 1 2 1 1 2 . 1 1 1 . 1 2 2 . 2 2 2 . 2 . . . . . . . . . . . . . . . .
;
run;

libname raw (work);

%macro jorm (prmem, base, better, worse, first, y, raw);
data wave_&y; set raw.&raw (keep = hhid pn &prmem &base &better &worse);
	array base [16] &base;
	array better [16] &better;
	array worse [16] &worse;
	array jorm [16] jorm_&y._1 - jorm_&y._16;

	if &first NE . then do;

		iqcode_dkrf_&y = 0;

		do i = 1 to 16;

			if base[i] = 1 then do; /*better*/
				if better[i] = 1 then jorm[i] = 1; /*much better*/
				else if better[i] in (2, 8, 9) then jorm[i] = 2; /*a bit better*/
			end;

			else if base[i] = 2 then jorm[i] = 3; /*same*/

			else if base[i] = 3 then do; /*worse*/
				if worse[i] in (4, 8, 9) then jorm[i] = 4; /*a bit worse*/
				else if worse[i] = 5 then jorm[i] = 5; /*much worse*/
			end;

			else if base[i] in (8, 9) then do; /*8=dk/na, 9=rf*/
				jorm[i] = .;
				iqcode_dkrf_&y = iqcode_dkrf_&y + 1; /*count of dk/na*/
			end;

			else if base[i] = 4 then do; /*4=NotApplicable - do NOT count as dk/rf*/
				jorm[i] = .;
			end;

		end;

		IQCODE_&y = mean (of jorm[*]); /*mean IQCODE score over non-missing items*/
		if iqcode_dkrf_&y > 3 then IQCODE_&y = .;	/* set to missing 4+ dk/rf*/
	end;

	IQCODE5_&y = IQCODE_&y - 5;
	label IQCODE5_&y = "Jorm IQCODE score (centered at 5): -4(much better) to 0(much worse), set to missing if 4+ items dk/nf, wave &y";

	if &prmem in (1, 2, 3, 4, 5) then pr_memsc5_&y = &prmem - 5;
	label pr_memsc5_&y = "proxy mem score centered at 5: -4(excellent) to 0(poor), wave &y";

proc sort; by hhid pn;
run;

data base;
	merge base wave_&y (keep = hhid pn IQCODE_&y IQCODE5_&y pr_memsc5_&y);
	by hhid pn;

	proc means nolabels; var IQCODE5_&y pr_memsc5_&y;
run;
%mend;

%jorm (prmem98,
       b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 b11 b12 b13 b14 b15 b16,
       g1 g2 g3 g4 g5 g6 g7 g8 g9 g10 g11 g12 g13 g14 g15 g16,
       w1 w2 w3 w4 w5 w6 w7 w8 w9 w10 w11 w12 w13 w14 w15 w16,
       b1, 98, wave98raw);
