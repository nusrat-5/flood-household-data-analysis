************************************************************
* SOCIOECONOMIC AND FLOOD DESCRIPTIVE ANALYSIS
* Project: Flood Household Data Analysis
* Software: Stata 15+
************************************************************

version 15.0
set more off

/********************************************************************************
STEPS 36.2–36.3: SOCIOECONOMIC AND FLOOD DESCRIPTIVE STATISTICS
********************************************************************************/
label values head_education education_lbl
label values head_occupation occupation_lbl
label values head_marital_status marital_lbl
local contvars hh_size head_age child_count working_age elderly_members earning_members dependency_ratio earning_ratio Avg_minc_Tk Estimated_loss_Tk_ loss_income_pct
tabstat `contvars', statistics(n mean sd min p25 p50 p75 max) columns(statistics)
tempname dpost
tempfile dtab
postfile `dpost' str32 variable double n mean sd min p25 median p75 max using "`dtab'", replace
foreach v of local contvars {
    quietly summarize `v', detail
    post `dpost' ("`v'") (r(N)) (r(mean)) (r(sd)) (r(min)) (r(p25)) (r(p50)) (r(p75)) (r(max))
}
postclose `dpost'
preserve
use "`dtab'", clear
export delimited using "`outdir'/tables/descriptive_continuous.csv", replace
restore
foreach v in head_education head_occupation head_marital_status upazila saving last_flood Max_fwater_level displacement d_water_contaminated toilet_unusable injured_hh_member warning_received {
    tab `v', missing
}
save "`outdir'/checkpoints/household_analysis_diagnostics_v4.dta", replace
tabstat Estimated_loss_Tk_ loss_income_pct, statistics(n mean sd min p50 max) columns(statistics)
