/********************************************************************************
FLOOD HOUSEHOLD DATA ANALYSIS — SYNTHETIC MASTER DO-FILE
Version: 5.1 | Descriptive and bivariate analysis retained in one master do-file
Required software: Stata 15 or newer
Inputs: synthetic_household_main.csv and synthetic_household_roster.csv

DEFAULT RUN:
  Raw import -> merge and rename -> labels -> validation -> construction
  -> economic cleaning and OLS diagnostics -> complete descriptive and bivariate
  analysis (Steps 36.2–37) -> illness counts -> model-readiness checks
  -> analysis-ready household dataset.

Optional sections 39–47 are OFF by default. Switch them on only after confirming
the relevant questionnaire coding, outcomes and model design. They are drafts,
not a record of results already run. PTSD and long-term adaptation require
additional validated inputs; immediate recovery is not long-term adaptation.

All descriptive and bivariate analysis remains together in this master do-file;
separate descriptive do-files are not required. Steps 36.2–37 are kept in sequence.

This is a reproducible reconstruction, not a verbatim transcript of all prior
interactive commands. Historical checkpoint data were independently checked
with Python; this complete Stata file has not been runtime-tested in Stata.
No original/confidential survey file is used or embedded.
All generated files go into a separate output directory; raw files are read-only.
Intermediate checkpoints include synthetic local fields; do not publish them.
The numeric-only public checkpoint excludes string/interview metadata.
********************************************************************************/

version 15.0
clear all
set more off
set seed 20261221
capture log close

* Run from the directory containing the two raw CSV files:
* do "Flood_Household_Synthetic_Master_v5.do"
* Or provide an input and output directory:
* do "Flood_Household_Synthetic_Master_v5.do" "data/raw" "master_outputs_v5"
args inputdir outdir
if trim("`inputdir'")=="" local inputdir "."
if trim("`outdir'")=="" local outdir "master_outputs_v5"

* ======================== OPTIONAL MODEL SWITCHES ==========================
* Default reproduces all completed stages and saves a separate ready dataset.
local run_child_poisson 0
local run_women_poisson 0
* Set to 1 only after confirming all 200 women's health responses are eligible.
local women_eligibility_confirmed 0
* These are explicitly provisional and not a validated PTSD diagnosis.
local run_distress_proxy 0
local run_healthcare_probit 0
* 99 in flood_health_facility is N/A in the reconstructed source; do not infer.
local facility99_is_noaccess 0
local run_joint_coping_recovery 0
local run_validated_ptsd 0
local run_longterm_adaptation 0
* Only supply an additional synthetic household file with verified binary
* ptsd_c, ptsd_w and/or adapt_infra, adapt_fin, adapt_livelihood as applicable.
local supplemental_outcomes ""
* ============================================================================

confirm file "`inputdir'/synthetic_household_main.csv"
confirm file "`inputdir'/synthetic_household_roster.csv"
capture mkdir "`outdir'"
foreach sub in checkpoints tables models figures {
    capture mkdir "`outdir'/`sub'"
}
log using "`outdir'/master_analysis.log", text replace

/********************************************************************************
STEPS 1–8: RAW CSV IMPORT, SCHEMA AUDIT AND RENAMING
Input schema must be the supplied 145-column synthetic household CSV in its
original order. A header-only read makes positional renaming fail safely if the
source schema has changed. Numeric codes are not silently recoded.
********************************************************************************/

import delimited using "`inputdir'/synthetic_household_main.csv", varnames(nonames) rowrange(1:1) stringcols(_all) clear
assert c(k)==145
assert _N==1
assert v1 == "hh_id"
assert v2 == "start"
assert v3 == "end"
assert v4 == "Name_of_the_interviewer_"
assert v5 == "Upazila"
assert v6 == "Union_of_Sonagazi"
assert v7 == "Union_of_Fulgazi"
assert v8 == "Date_of_interview"
assert v9 == "Name_of_the_respondent"
assert v10 == "Total_number_of_household_member_"
assert v11 == "Type_of_house_"
assert v12 == "Main_source_of_drinking_water_"
assert v13 == "What_kind_of_toilet_se_"
assert v14 == "Year_of_last_major_flood_event_"
assert v15 == "Months_of_this_flood_"
assert v16 == "Months_of_this_flood___april"
assert v17 == "Months_of_this_flood___may"
assert v18 == "Months_of_this_flood___june"
assert v19 == "Months_of_this_flood___july"
assert v20 == "Months_of_this_flood___august"
assert v21 == "Months_of_this_flood___september"
assert v22 == "Were_you_displaced_or_evacuate"
assert v23 == "Maximum_floodwater_l_or_"
assert v24 == "Estimated_value_of_loss_Tk_"
assert v25 == "Was_drinking_water_c_"
assert v26 == "Was_toilet_unusable_g_flood_"
assert v27 == "Did_any_household_member_get_i"
assert v28 == "Did_household_receiv_arning_"
assert v29 == "Do_you_have_any_child_under_1"
assert v30 == "Did_the_child_suffer_illness_d"
assert v31 == "Common_illnesses_experienced_d"
assert v32 == "Common_illnesses_experienced_d__1"
assert v33 == "Common_illnesses_experienced_d__2"
assert v34 == "Common_illnesses_experienced_d__3"
assert v35 == "Common_illnesses_experienced_d__4"
assert v36 == "Common_illnesses_experienced_d__5"
assert v37 == "Common_illnesses_experienced_d__6"
assert v38 == "Common_illnesses_experienced_d__7"
assert v39 == "Common_illnesses_experienced_d__8"
assert v40 == "Other_illness_for_children"
assert v41 == "Protein_fish_meat_ek_"
assert v42 == "Protein_fish_meat_ek__001"
assert v43 == "Was_breastfeeding_disrupted_"
assert v44 == "Did_the_child_lose_w_ter_flood_"
assert v45 == "Did_child_appear_fea_flood_"
assert v46 == "Did_child_have_night_"
assert v47 == "Did_child_become_agg_wn_"
assert v48 == "Was_school_attendanc_nt_"
assert v49 == "Protein_consumption_ek_"
assert v50 == "Protein_consumption_ek__001"
assert v51 == "Type_of_illness"
assert v52 == "Type_of_illness__1"
assert v53 == "Type_of_illness__2"
assert v54 == "Type_of_illness__3"
assert v55 == "Type_of_illness__4"
assert v56 == "Type_of_illness__5"
assert v57 == "Type_of_illness__6"
assert v58 == "Type_of_illness__7"
assert v59 == "Type_of_illness__8"
assert v60 == "Type_of_illness__9"
assert v61 == "Type_of_illness__10"
assert v62 == "Other_illness_women"
assert v63 == "Did_elderly_women_above_50_ag"
assert v64 == "Was_medical_treatmen_omen_"
assert v65 == "Did_you_have_any_pregnant_woma"
assert v66 == "Did_flood_disrupt_an_ANC_"
assert v67 == "Did_the_mother_recei_ion_TT_"
assert v68 == "Was_the_child_born_during_or_a"
assert v69 == "Did_any_child_die_du_very_"
assert v70 == "Received_postnatal_c_irth_PPC_"
assert v71 == "Did_you_have_any_lactating_wom"
assert v72 == "Did_you_experience_breastfeedi"
assert v73 == "Main_challenges"
assert v74 == "Main_challenges__1"
assert v75 == "Main_challenges__2"
assert v76 == "Main_challenges__3"
assert v77 == "Main_challenges__4"
assert v78 == "Main_challenges__5"
assert v79 == "Was_baby_given_speci_"
assert v80 == "Felt_anxious_or_fear_"
assert v81 == "Felt_sad_or_lost_int_"
assert v82 == "Not_being_able_to_st_"
assert v83 == "Nearest_health_facil_rmally_used_"
assert v84 == "Which_facility_was_a_ing_flood_"
assert v85 == "Transport_available_during_and"
assert v86 == "Was_there_any_mobile_od_"
assert v87 == "Did_you_seek_treatme_issues_"
assert v88 == "Did_you_get_treatment_for_chil"
assert v89 == "Who_provided_child_h_e_services_"
assert v90 == "Who_provided_child_h_e_services___1"
assert v91 == "Who_provided_child_h_e_services___2"
assert v92 == "Who_provided_child_h_e_services___3"
assert v93 == "Who_provided_child_h_e_services___4"
assert v94 == "Who_provided_child_h_e_services___5"
assert v95 == "Did_you_seek_treatme_issues__001"
assert v96 == "Did_you_get_treatment_for_wome"
assert v97 == "Who_provided_women_h_e_services_"
assert v98 == "Who_provided_women_h_e_services___1"
assert v99 == "Who_provided_women_h_e_services___2"
assert v100 == "Who_provided_women_h_e_services___3"
assert v101 == "Who_provided_women_h_e_services___4"
assert v102 == "Who_provided_women_h_e_services___5"
assert v103 == "Average_monthly_hous_od_Tk_"
assert v104 == "Other_factor_affecting_income_generation"
assert v105 == "Household_has_saving_ncies_"
assert v106 == "Women_participate_in_ood_"
assert v107 == "Did_you_get_financial_help_or_"
assert v108 == "What_type_of_help_did_you_rece"
assert v109 == "What_type_of_help_did_you_rece__1"
assert v110 == "What_type_of_help_did_you_rece__2"
assert v111 == "What_type_of_help_did_you_rece__3"
assert v112 == "What_type_of_help_did_you_rece__4"
assert v113 == "What_type_of_help_did_you_rece__5"
assert v114 == "What_type_of_help_did_you_rece__6"
assert v115 == "Other_services_received"
assert v116 == "Were_supports_adequate_"
assert v117 == "Household_coping_measures_duri"
assert v118 == "Household_coping_measures_duri__1"
assert v119 == "Household_coping_measures_duri__2"
assert v120 == "Household_coping_measures_duri__3"
assert v121 == "Household_coping_measures_duri__4"
assert v122 == "Household_coping_measures_duri__5"
assert v123 == "Household_coping_measures_duri__6"
assert v124 == "Household_coping_measures_duri__7"
assert v125 == "Household_coping_measures_duri__8"
assert v126 == "Household_coping_measures_duri__9"
assert v127 == "Household_coping_measures_duri__10"
assert v128 == "Other_coping_measure"
assert v129 == "Post_flood_immediate_recovery_"
assert v130 == "Post_flood_immediate_recovery___1"
assert v131 == "Post_flood_immediate_recovery___2"
assert v132 == "Post_flood_immediate_recovery___3"
assert v133 == "Post_flood_immediate_recovery___4"
assert v134 == "Post_flood_immediate_recovery___5"
assert v135 == "Post_flood_immediate_recovery___6"
assert v136 == "Post_flood_immediate_recovery___7"
assert v137 == "Post_flood_immediate_recovery___8"
assert v138 == "Post_flood_immediate_recovery___9"
assert v139 == "Post_flood_immediate_recovery___10"
assert v140 == "Post_flood_immediate_recovery___11"
assert v141 == "Post_flood_immediate_recovery___12"
assert v142 == "Post_flood_immediate_recovery___13"
assert v143 == "Post_flood_immediate_recovery___14"
assert v144 == "Post_flood_immediate_recovery___15"
assert v145 == "Other_post_flood_imm_iate_recovery_action"

* Reimport all observations, retaining the confirmed file order.
import delimited using "`inputdir'/synthetic_household_main.csv", varnames(nonames) rowrange(2) asdouble clear ///
    stringcols(2 3 4 8 9 15 31 40 51 62 73 104 108 115 117 128 129 145) ///
    numericcols(1 5 6 7 10 11 12 13 14 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 32 33 34 35 36 37 38 39 41 42 43 44 45 46 47 48 49 50 52 53 54 55 56 57 58 59 60 61 63 64 65 66 67 68 69 70 71 72 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 102 103 105 106 107 109 110 111 112 113 114 116 118 119 120 121 122 123 124 125 126 127 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144)
assert c(k)==145
assert _N==200
rename v1 hh_id
char hh_id[source_header] "hh_id"
label variable hh_id "Household ID"
rename v2 start
char start[source_header] "start"
rename v3 end
char end[source_header] "end"
rename v4 interviewer
char interviewer[source_header] "Name_of_the_interviewer_"
label variable interviewer "Name of interviewer"
rename v5 upazila
char upazila[source_header] "Upazila"
label variable upazila "Upazila"
rename v6 union_sonagazi
char union_sonagazi[source_header] "Union_of_Sonagazi"
label variable union_sonagazi "Union of Sonagazi"
rename v7 union_fulgazi
char union_fulgazi[source_header] "Union_of_Fulgazi"
label variable union_fulgazi "Union of Fulgazi"
rename v8 interview_date
char interview_date[source_header] "Date_of_interview"
label variable interview_date "Date of interview"
rename v9 respondent
char respondent[source_header] "Name_of_the_respondent"
label variable respondent "Name of respondent"
rename v10 hh_size
char hh_size[source_header] "Total_number_of_household_member_"
label variable hh_size "Total number of household members"
rename v11 house_type
char house_type[source_header] "Type_of_house_"
label variable house_type "Type of house"
rename v12 drinking_water_
char drinking_water_[source_header] "Main_source_of_drinking_water_"
label variable drinking_water_ "Main source of drinking water"
rename v13 toilet
char toilet[source_header] "What_kind_of_toilet_se_"
label variable toilet "Type of sanitation facility"
rename v14 last_flood
char last_flood[source_header] "Year_of_last_major_flood_event_"
label variable last_flood "Year of last major flood"
rename v15 Months_of_this_flood_
char Months_of_this_flood_[source_header] "Months_of_this_flood_"
rename v16 Months_of_this_flood___april
char Months_of_this_flood___april[source_header] "Months_of_this_flood___april"
rename v17 Months_of_this_flood___may
char Months_of_this_flood___may[source_header] "Months_of_this_flood___may"
rename v18 Months_of_this_flood___june
char Months_of_this_flood___june[source_header] "Months_of_this_flood___june"
rename v19 Months_of_this_flood___july
char Months_of_this_flood___july[source_header] "Months_of_this_flood___july"
rename v20 Months_of_this_flood___august
char Months_of_this_flood___august[source_header] "Months_of_this_flood___august"
rename v21 Months_of_this_flood___september
char Months_of_this_flood___september[source_header] "Months_of_this_flood___september"
rename v22 displacement
char displacement[source_header] "Were_you_displaced_or_evacuate"
label variable displacement "Displacement or evacuation during flood"
rename v23 Max_fwater_level
char Max_fwater_level[source_header] "Maximum_floodwater_l_or_"
label variable Max_fwater_level "Maximum floodwater level"
rename v24 Estimated_loss_Tk_
char Estimated_loss_Tk_[source_header] "Estimated_value_of_loss_Tk_"
label variable Estimated_loss_Tk_ "Estimated flood-related loss (BDT)"
rename v25 d_water_contaminated
char d_water_contaminated[source_header] "Was_drinking_water_c_"
label variable d_water_contaminated "Drinking water contamination"
rename v26 toilet_unusable
char toilet_unusable[source_header] "Was_toilet_unusable_g_flood_"
label variable toilet_unusable "Toilet unusable during flood"
rename v27 injured_hh_member
char injured_hh_member[source_header] "Did_any_household_member_get_i"
label variable injured_hh_member "Household member injured during flood"
rename v28 warning_received
char warning_received[source_header] "Did_household_receiv_arning_"
label variable warning_received "Flood warning received"
rename v29 child_under_14
char child_under_14[source_header] "Do_you_have_any_child_under_1"
label variable child_under_14 "Presence of children aged below 14"
rename v30 child_suffer_illness
char child_suffer_illness[source_header] "Did_the_child_suffer_illness_d"
label variable child_suffer_illness "Child suffered illness during flood"
rename v31 Common_illnesses_experienced_d
char Common_illnesses_experienced_d[source_header] "Common_illnesses_experienced_d"
rename v32 c_diarrhea
char c_diarrhea[source_header] "Common_illnesses_experienced_d__1"
label variable c_diarrhea "Child diarrhea"
rename v33 c_fever
char c_fever[source_header] "Common_illnesses_experienced_d__2"
label variable c_fever "Child fever"
rename v34 c_skin
char c_skin[source_header] "Common_illnesses_experienced_d__3"
label variable c_skin "Child skin disease"
rename v35 c_respiratory
char c_respiratory[source_header] "Common_illnesses_experienced_d__4"
label variable c_respiratory "Child respiratory infection"
rename v36 c_malnutrition
char c_malnutrition[source_header] "Common_illnesses_experienced_d__5"
label variable c_malnutrition "Child malnutrition"
rename v37 c_snakebite
char c_snakebite[source_header] "Common_illnesses_experienced_d__6"
label variable c_snakebite "Child snakebite"
rename v38 c_pinkeye
char c_pinkeye[source_header] "Common_illnesses_experienced_d__7"
label variable c_pinkeye "Child pink eye"
rename v39 c_other
char c_other[source_header] "Common_illnesses_experienced_d__8"
label variable c_other "Other childhood illness"
rename v40 Other_illness_for_children
char Other_illness_for_children[source_header] "Other_illness_for_children"
rename v41 Protein_d_flood
char Protein_d_flood[source_header] "Protein_fish_meat_ek_"
label variable Protein_d_flood "Child protein consumption during flood"
rename v42 Protein_a_flood
char Protein_a_flood[source_header] "Protein_fish_meat_ek__001"
label variable Protein_a_flood "Child protein consumption after flood"
rename v43 breastfeeding_disrupted
char breastfeeding_disrupted[source_header] "Was_breastfeeding_disrupted_"
label variable breastfeeding_disrupted "Breastfeeding disrupted"
rename v44 child_weight_loss
char child_weight_loss[source_header] "Did_the_child_lose_w_ter_flood_"
label variable child_weight_loss "Child weight loss"
rename v45 fearful_panic
char fearful_panic[source_header] "Did_child_appear_fea_flood_"
label variable fearful_panic "Child fear or panic"
rename v46 nightmares_cry
char nightmares_cry[source_header] "Did_child_have_night_"
label variable nightmares_cry "Child nightmares or crying"
rename v47 aggressive_withdrawn
char aggressive_withdrawn[source_header] "Did_child_become_agg_wn_"
label variable aggressive_withdrawn "Child aggressive or withdrawn behavior"
rename v48 school_interrupted
char school_interrupted[source_header] "Was_school_attendanc_nt_"
label variable school_interrupted "School attendance interrupted"
rename v49 Protein_b_flood_w
char Protein_b_flood_w[source_header] "Protein_consumption_ek_"
label variable Protein_b_flood_w "Women's protein consumption before flood"
rename v50 Protein_a_flood_w
char Protein_a_flood_w[source_header] "Protein_consumption_ek__001"
label variable Protein_a_flood_w "Women's protein consumption after flood"
rename v51 Type_of_illness
char Type_of_illness[source_header] "Type_of_illness"
rename v52 w_diarrhea
char w_diarrhea[source_header] "Type_of_illness__1"
label variable w_diarrhea "Women's diarrhea"
rename v53 w_fever
char w_fever[source_header] "Type_of_illness__2"
label variable w_fever "Women's fever"
rename v54 w_skin
char w_skin[source_header] "Type_of_illness__3"
label variable w_skin "Women's skin disease"
rename v55 w_respiratory
char w_respiratory[source_header] "Type_of_illness__4"
label variable w_respiratory "Women's respiratory infection"
rename v56 w_malnutrition
char w_malnutrition[source_header] "Type_of_illness__5"
label variable w_malnutrition "Women's malnutrition"
rename v57 w_snakebite
char w_snakebite[source_header] "Type_of_illness__6"
label variable w_snakebite "Women's snakebite"
rename v58 w_jointpain
char w_jointpain[source_header] "Type_of_illness__7"
label variable w_jointpain "Women's joint pain"
rename v59 w_pinkeye
char w_pinkeye[source_header] "Type_of_illness__8"
label variable w_pinkeye "Women's pink eye"
rename v60 w_other
char w_other[source_header] "Type_of_illness__9"
label variable w_other "Other illness among women"
rename v61 w_none
char w_none[source_header] "Type_of_illness__10"
label variable w_none "No reported illness among women"
rename v62 Other_illness_women
char Other_illness_women[source_header] "Other_illness_women"
rename v63 elderly_women_illness
char elderly_women_illness[source_header] "Did_elderly_women_above_50_ag"
label variable elderly_women_illness "Illness among women aged above 50"
rename v64 elderly_treatment
char elderly_treatment[source_header] "Was_medical_treatmen_omen_"
label variable elderly_treatment "Medical treatment accessible for elderly women"
rename v65 pregnant_women
char pregnant_women[source_header] "Did_you_have_any_pregnant_woma"
label variable pregnant_women "Presence of pregnant women during flood"
rename v66 anc_disrupted
char anc_disrupted[source_header] "Did_flood_disrupt_an_ANC_"
label variable anc_disrupted "Disruption of antenatal care visits"
rename v67 tt_vaccination
char tt_vaccination[source_header] "Did_the_mother_recei_ion_TT_"
label variable tt_vaccination "Received tetanus toxoid vaccination"
rename v68 childbirth_flood
char childbirth_flood[source_header] "Was_the_child_born_during_or_a"
label variable childbirth_flood "Childbirth during or after flood"
rename v69 child_death_delivery
char child_death_delivery[source_header] "Did_any_child_die_du_very_"
label variable child_death_delivery "Child death during delivery"
rename v70 postnatal_care
char postnatal_care[source_header] "Received_postnatal_c_irth_PPC_"
label variable postnatal_care "Received postnatal care"
rename v71 lactating_women
char lactating_women[source_header] "Did_you_have_any_lactating_wom"
label variable lactating_women "Presence of lactating women"
rename v72 breastfeeding_challenges
char breastfeeding_challenges[source_header] "Did_you_experience_breastfeedi"
label variable breastfeeding_challenges "Breastfeeding challenges"
rename v73 Main_challenges
char Main_challenges[source_header] "Main_challenges"
rename v74 Main_challenges__1
char Main_challenges__1[source_header] "Main_challenges__1"
rename v75 Main_challenges__2
char Main_challenges__2[source_header] "Main_challenges__2"
rename v76 Main_challenges__3
char Main_challenges__3[source_header] "Main_challenges__3"
rename v77 Main_challenges__4
char Main_challenges__4[source_header] "Main_challenges__4"
rename v78 Main_challenges__5
char Main_challenges__5[source_header] "Main_challenges__5"
rename v79 baby_special_food
char baby_special_food[source_header] "Was_baby_given_speci_"
label variable baby_special_food "Baby received special food"
rename v80 anxious_fearful
char anxious_fearful[source_header] "Felt_anxious_or_fear_"
label variable anxious_fearful "Reported anxiety or fear"
rename v81 sad_lost_interest
char sad_lost_interest[source_header] "Felt_sad_or_lost_int_"
label variable sad_lost_interest "Reported sadness or loss of interest"
rename v82 stop_worrying
char stop_worrying[source_header] "Not_being_able_to_st_"
label variable stop_worrying "Unable to stop worrying"
rename v83 usual_health_facility
char usual_health_facility[source_header] "Nearest_health_facil_rmally_used_"
label variable usual_health_facility "Healthcare facility normally used"
rename v84 flood_health_facility
char flood_health_facility[source_header] "Which_facility_was_a_ing_flood_"
label variable flood_health_facility "Healthcare facility accessible during flood"
rename v85 Transport_d_flood
char Transport_d_flood[source_header] "Transport_available_during_and"
label variable Transport_d_flood "Transport availability during flood"
rename v86 mobile_clinic
char mobile_clinic[source_header] "Was_there_any_mobile_od_"
label variable mobile_clinic "Availability of mobile healthcare services"
rename v87 seek_c_treatment
char seek_c_treatment[source_header] "Did_you_seek_treatme_issues_"
label variable seek_c_treatment "Sought treatment for child"
rename v88 get_treatment_c
char get_treatment_c[source_header] "Did_you_get_treatment_for_chil"
label variable get_treatment_c "Child received treatment"
rename v89 Who_provided_child_h_e_services_
char Who_provided_child_h_e_services_[source_header] "Who_provided_child_h_e_services_"
char v90[source_header] "Who_provided_child_h_e_services___1"
label variable v90 "Who_provided_child_h_e_services___1"
char v91[source_header] "Who_provided_child_h_e_services___2"
label variable v91 "Who_provided_child_h_e_services___2"
char v92[source_header] "Who_provided_child_h_e_services___3"
label variable v92 "Who_provided_child_h_e_services___3"
char v93[source_header] "Who_provided_child_h_e_services___4"
label variable v93 "Who_provided_child_h_e_services___4"
char v94[source_header] "Who_provided_child_h_e_services___5"
label variable v94 "Who_provided_child_h_e_services___5"
rename v95 seek_w_treatment
char seek_w_treatment[source_header] "Did_you_seek_treatme_issues__001"
label variable seek_w_treatment "Sought treatment for women"
rename v96 get_w_treatment
char get_w_treatment[source_header] "Did_you_get_treatment_for_wome"
label variable get_w_treatment "Women received treatment"
rename v97 Who_provided_women_h_e_services_
char Who_provided_women_h_e_services_[source_header] "Who_provided_women_h_e_services_"
char v98[source_header] "Who_provided_women_h_e_services___1"
label variable v98 "Who_provided_women_h_e_services___1"
char v99[source_header] "Who_provided_women_h_e_services___2"
label variable v99 "Who_provided_women_h_e_services___2"
char v100[source_header] "Who_provided_women_h_e_services___3"
label variable v100 "Who_provided_women_h_e_services___3"
char v101[source_header] "Who_provided_women_h_e_services___4"
label variable v101 "Who_provided_women_h_e_services___4"
char v102[source_header] "Who_provided_women_h_e_services___5"
label variable v102 "Who_provided_women_h_e_services___5"
rename v103 Avg_minc_Tk
char Avg_minc_Tk[source_header] "Average_monthly_hous_od_Tk_"
label variable Avg_minc_Tk "Monthly household income before flood (BDT)"
rename v104 Other_factor_affecting_income_ge
char Other_factor_affecting_income_ge[source_header] "Other_factor_affecting_income_generation"
label variable Other_factor_affecting_income_ge "Other_factor_affecting_income_generation"
rename v105 saving
char saving[source_header] "Household_has_saving_ncies_"
label variable saving "Household has emergency savings"
rename v106 Women_health_decisions
char Women_health_decisions[source_header] "Women_participate_in_ood_"
label variable Women_health_decisions "Women's participation in healthcare decisions"
rename v107 financial_help
char financial_help[source_header] "Did_you_get_financial_help_or_"
label variable financial_help "Received help or services during or after flood"
rename v108 What_type_of_help_did_you_rece
char What_type_of_help_did_you_rece[source_header] "What_type_of_help_did_you_rece"
rename v109 What_type_of_help_did_you_rece__
char What_type_of_help_did_you_rece__[source_header] "What_type_of_help_did_you_rece__1"
label variable What_type_of_help_did_you_rece__ "What_type_of_help_did_you_rece__1"
char v110[source_header] "What_type_of_help_did_you_rece__2"
label variable v110 "What_type_of_help_did_you_rece__2"
char v111[source_header] "What_type_of_help_did_you_rece__3"
label variable v111 "What_type_of_help_did_you_rece__3"
char v112[source_header] "What_type_of_help_did_you_rece__4"
label variable v112 "What_type_of_help_did_you_rece__4"
char v113[source_header] "What_type_of_help_did_you_rece__5"
label variable v113 "What_type_of_help_did_you_rece__5"
char v114[source_header] "What_type_of_help_did_you_rece__6"
label variable v114 "What_type_of_help_did_you_rece__6"
rename v115 Other_services_received
char Other_services_received[source_header] "Other_services_received"
rename v116 support_adequate
char support_adequate[source_header] "Were_supports_adequate_"
label variable support_adequate "Adequacy of received support"
rename v117 Household_coping_measures_duri
char Household_coping_measures_duri[source_header] "Household_coping_measures_duri"
rename v118 cop_asset
char cop_asset[source_header] "Household_coping_measures_duri__1"
label variable cop_asset "Sold or mortgaged land or assets"
rename v119 cop_formal_loan
char cop_formal_loan[source_header] "Household_coping_measures_duri__2"
label variable cop_formal_loan "Borrowed from formal institutions"
rename v120 cop_informal_loan
char cop_informal_loan[source_header] "Household_coping_measures_duri__3"
label variable cop_informal_loan "Borrowed from informal sources"
rename v121 cop_ate_less
char cop_ate_less[source_header] "Household_coping_measures_duri__4"
label variable cop_ate_less "Reduced food consumption"
rename v122 cop_food_aid
char cop_food_aid[source_header] "Household_coping_measures_duri__5"
label variable cop_food_aid "Received food aid"
rename v123 cop_migration
char cop_migration[source_header] "Household_coping_measures_duri__6"
label variable cop_migration "Migration for employment"
rename v124 cop_school
char cop_school[source_header] "Household_coping_measures_duri__7"
label variable cop_school "Kept children home from school"
rename v125 cop_offfarm
char cop_offfarm[source_header] "Household_coping_measures_duri__8"
label variable cop_offfarm "Sought off-farm employment"
rename v126 cop_nothing
char cop_nothing[source_header] "Household_coping_measures_duri__9"
label variable cop_nothing "No coping measures"
rename v127 cop_other
char cop_other[source_header] "Household_coping_measures_duri__10"
label variable cop_other "Other coping measures"
rename v128 Other_coping_measure
char Other_coping_measure[source_header] "Other_coping_measure"
rename v129 Post_flood_immediate_recovery_
char Post_flood_immediate_recovery_[source_header] "Post_flood_immediate_recovery_"
rename v130 rec_asset
char rec_asset[source_header] "Post_flood_immediate_recovery___1"
label variable rec_asset "Asset sale or mortgage"
rename v131 rec_formal_loan
char rec_formal_loan[source_header] "Post_flood_immediate_recovery___2"
label variable rec_formal_loan "Formal borrowing"
rename v132 rec_informal_loan
char rec_informal_loan[source_header] "Post_flood_immediate_recovery___3"
label variable rec_informal_loan "Informal borrowing"
rename v133 rec_ate_less
char rec_ate_less[source_header] "Post_flood_immediate_recovery___4"
label variable rec_ate_less "Reduced food consumption"
rename v134 rec_job
char rec_job[source_header] "Post_flood_immediate_recovery___5"
label variable rec_job "Employment-related recovery"
rename v135 rec_school
char rec_school[source_header] "Post_flood_immediate_recovery___6"
label variable rec_school "School-related recovery"
rename v136 rec_offfarm
char rec_offfarm[source_header] "Post_flood_immediate_recovery___7"
label variable rec_offfarm "Off-farm employment"
rename v137 rec_housing
char rec_housing[source_header] "Post_flood_immediate_recovery___8"
label variable rec_housing "Housing-related recovery"
rename v138 rec_help
char rec_help[source_header] "Post_flood_immediate_recovery___9"
label variable rec_help "Received recovery assistance"
rename v139 rec_savings
char rec_savings[source_header] "Post_flood_immediate_recovery___10"
label variable rec_savings "Used savings"
rename v140 rec_counselling
char rec_counselling[source_header] "Post_flood_immediate_recovery___11"
label variable rec_counselling "Counselling support"
rename v141 rec_training
char rec_training[source_header] "Post_flood_immediate_recovery___12"
label variable rec_training "Training support"
rename v142 rec_elevated
char rec_elevated[source_header] "Post_flood_immediate_recovery___13"
label variable rec_elevated "Elevation-related recovery"
rename v143 rec_livestock
char rec_livestock[source_header] "Post_flood_immediate_recovery___14"
label variable rec_livestock "Livestock-related recovery"
rename v144 rec_other
char rec_other[source_header] "Post_flood_immediate_recovery___15"
label variable rec_other "Other recovery measures"
rename v145 Other_post_flood_imm_iate_recove
char Other_post_flood_imm_iate_recove[source_header] "Other_post_flood_imm_iate_recovery_action"
label variable Other_post_flood_imm_iate_recove "Other_post_flood_imm_iate_recovery_action"

isid hh_id
assert _N==200
assert hh_size>0 & !missing(hh_size)
save "`outdir'/checkpoints/main_data.dta", replace

import delimited using "`inputdir'/synthetic_household_roster.csv", varnames(1) case(preserve) clear
assert c(k)==7
isid hh_id member_id
assert _N==1022
rename Relation_to_household_head_ relation
rename Age_ age
rename Marital_Status_ marital_status
rename Education_Highest_c_s_passed_ education
rename Current_occupation_ occupation
assert !missing(age) & age>=0 & age<110 & age==floor(age)
assert inrange(occupation,1,7)
assert inrange(relation,1,12)
assert inrange(education,1,7)
assert inrange(marital_status,1,4)
save "`outdir'/checkpoints/roster_data.dta", replace

/********************************************************************************
STEPS 9–16: MERGE, ORIGINAL VALUE LABELS AND ROSTER VALIDATION
********************************************************************************/
use "`outdir'/checkpoints/main_data.dta", clear
merge 1:m hh_id using "`outdir'/checkpoints/roster_data.dta"
tab _merge
assert _merge==3
drop _merge
isid hh_id member_id
assert _N==1022
bysort hh_id: assert _N==hh_size
tempvar headflag head_n childflag
gen byte `headflag'=relation==1
bysort hh_id: egen `head_n'=total(`headflag')
assert `head_n'==1
gen byte `childflag'=age<14
bysort hh_id: egen child_count=total(`childflag')
gen byte has_child=child_count>0
assert has_child==child_under_14
drop `headflag' `head_n' `childflag'
sort hh_id member_id
save "`outdir'/checkpoints/merged_data.dta", replace
* Variables were renamed at import for robust long-header handling.
save "`outdir'/checkpoints/renamed_data.dta", replace
label define occupation_lbl 1 "Day labor" 2 "Self-employment farming" 3 "Non-farm self-employment" 4 "Low-income professions" 5 "High-income professions" 6 "Non-earning occupation" 7 "Housewife", replace
label define education_lbl 1 "Never attended" 2 "Class 1-5 passed" 3 "Class 6-10 passed" 4 "SSC passed" 5 "HSC passed" 6 "Honors" 7 "Masters", replace
label define marital_lbl 1 "Never married" 2 "Married" 3 "Widow/Widower" 4 "Divorced/Separated", replace
label define relation_lbl 1 "Household head" 2 "Spouse" 3 "Son/Daughter" 4 "Son/Daughter-in-law" 5 "Grandchild" 6 "Brother/Sister" 7 "Brother/Sister-in-law" 8 "Niece/Nephew" 9 "Father/Mother" 10 "Grandparent" 11 "Other relative" 12 "Servant", replace
label define area 1 "Sonagazi" 2 "Fulgazi", replace
label define yesno 0 "No" 1 "Yes", replace
label values upazila area
label values displacement yesno
label values d_water_contaminated yesno
label values toilet_unusable yesno
label values injured_hh_member yesno
label values warning_received yesno
label values child_under_14 yesno
label values child_suffer_illness yesno
label values saving yesno
label values Women_health_decisions yesno
label values financial_help yesno
label variable member_id "Household member ID"
label values relation relation_lbl
label variable relation "Relationship to household head"
label variable age "Age in years"
label values marital_status marital_lbl
label variable marital_status "Marital status"
label values education education_lbl
label variable education "Highest education completed"
label values occupation occupation_lbl
label variable occupation "Current occupation"
label variable child_count "Number of children aged below 14"
label values has_child yesno
label variable has_child "Household has children aged below 14"

* Floodwater labels confirmed against the prior mapping used in the workflow.
label define floodwater_lbl 1 "Below floor" 2 "At floor" 3 "Knee-high" 4 "Waist-high" 5 "Above waist", replace
label values Max_fwater_level floodwater_lbl
foreach v in c_diarrhea c_fever c_skin c_respiratory c_malnutrition c_snakebite c_pinkeye c_other w_diarrhea w_fever w_skin w_respiratory w_malnutrition w_snakebite w_jointpain w_pinkeye w_other w_none {
    label values `v' yesno
}
save "`outdir'/checkpoints/labeled_data.dta", replace
foreach v in child_under_14 displacement d_water_contaminated toilet_unusable injured_hh_member warning_received saving w_none {
    assert inlist(`v',0,1)
}
assert inlist(child_suffer_illness,0,1) if child_under_14==1
assert missing(child_suffer_illness) if child_under_14==0
assert inlist(upazila,1,2)
assert inrange(Max_fwater_level,1,5)
assert Avg_minc_Tk>0 & !missing(Avg_minc_Tk)
assert Estimated_loss_Tk_>=0 & !missing(Estimated_loss_Tk_)
assert missing(union_fulgazi) if upazila==1
assert missing(union_sonagazi) if upazila==2
save "`outdir'/checkpoints/validated_data.dta", replace

/********************************************************************************
STEPS 17–28: DERIVE ROSTER-BASED HOUSEHOLD VARIABLES, CONSTRUCT HOUSEHOLD FILE
Health outcomes are HOUSEHOLD-level. Never fit a health regression on the
1,022 repeated household rows from the roster merge.
********************************************************************************/
tempvar head age014 age1564 age65 earner
gen byte `head'=relation==1
gen byte `age014'=inrange(age,0,14)
gen byte `age1564'=inrange(age,15,64)
gen byte `age65'=age>=65
gen byte `earner'=inrange(occupation,1,5)
foreach v in age education occupation marital_status {
    bysort hh_id: egen head_`v'=max(cond(`head',`v',.))
}
label values head_occupation occupation_lbl
label values head_education education_lbl
label values head_marital_status marital_lbl
label variable head_age "Age of household head"
label variable head_education "Education of household head"
label variable head_occupation "Occupation of household head"
label variable head_marital_status "Marital status of household head"
bysort hh_id: egen children_0_14=total(`age014')
bysort hh_id: egen working_age=total(`age1564')
bysort hh_id: egen elderly_members=total(`age65')
bysort hh_id: egen earning_members=total(`earner')
gen non_earning_members=hh_size-earning_members
gen dependent_members=children_0_14+elderly_members
gen double dependency_ratio=100*dependent_members/working_age if working_age>0
gen double earning_ratio=earning_members/hh_size
gen double earning_percentage=100*earning_ratio
label variable child_count "Number of children aged below 14"
label variable hh_size "Total household members"
label variable dependency_ratio "Dependents per 100 working-age members"
label variable earning_ratio "Earning members divided by household size"
assert children_0_14+working_age+elderly_members==hh_size
assert child_count<=children_0_14
assert inrange(earning_members,0,hh_size)
drop `age014' `age1564' `age65' `earner'
* Use preserve so temporary head marker is never persisted in checkpoints.
preserve
drop `head'
save "`outdir'/checkpoints/constructed_data.dta", replace
save "`outdir'/checkpoints/individual_analysis_data.dta", replace
restore
keep if `head'==1
drop `head' member_id relation age marital_status education occupation
isid hh_id
assert _N==200
assert child_under_14==(child_count>0)
assert abs(earning_ratio-earning_members/hh_size)<1e-7
save "`outdir'/checkpoints/household_analysis_data.dta", replace

* Missingness and IQR review. No rows are removed merely because flagged.
misstable summarize, all
misstable patterns
foreach v in Avg_minc_Tk Estimated_loss_Tk_ {
    quietly summarize `v', detail
    local q1=r(p25)
    local q3=r(p75)
    local iqr=`q3'-`q1'
    local tag "loss"
    if "`v'"=="Avg_minc_Tk" local tag "income"
    gen byte `tag'_outlier=(`v'<`q1'-1.5*`iqr' | `v'>`q3'+1.5*`iqr') if !missing(`v')
    gen byte `tag'_extreme=(`v'<`q1'-3*`iqr' | `v'>`q3'+3*`iqr') if !missing(`v')
}
gen byte financial_extreme=income_extreme==1 | loss_extreme==1
gen byte income_earning_review=earning_members==0 & Avg_minc_Tk>0
gen byte verification_flag=financial_extreme==1 | income_earning_review==1
tab financial_extreme income_earning_review, missing
tab verification_flag, missing
save "`outdir'/checkpoints/cleaned_household_data.dta", replace

/********************************************************************************
STEPS 29–34: FINANCIAL BURDEN AND LOG TRANSFORMATIONS
********************************************************************************/
gen double annual_income=12*Avg_minc_Tk
gen double loss_income_ratio=Estimated_loss_Tk_/annual_income
gen double loss_income_pct=100*loss_income_ratio
foreach t in 25 50 100 {
    gen byte loss_above_`t'=loss_income_pct>`t' if !missing(loss_income_pct)
    label values loss_above_`t' yesno
    tab loss_above_`t', missing
}
save "`outdir'/checkpoints/household_analysis_v1.dta", replace
gen double per_capita_income=Avg_minc_Tk/hh_size
gen double per_capita_loss=Estimated_loss_Tk_/hh_size
gen double ln_income=ln(Avg_minc_Tk)
gen double ln_loss=ln(Estimated_loss_Tk_+1)
gen double ln_pc_income=ln(per_capita_income)
gen double ln_pc_loss=ln(per_capita_loss+1)
label variable ln_income "Natural log of monthly household income"
label variable ln_loss "Natural log of estimated flood loss plus one"
label variable loss_income_pct "Flood loss as percentage of annual income"
assert !missing(ln_income,ln_loss,ln_pc_income,ln_pc_loss)
save "`outdir'/checkpoints/household_analysis_v2.dta", replace

/********************************************************************************
STEP 35: PREVIOUS OLS MODEL, DIAGNOSTICS AND SENSITIVITY CHECKS
This is the existing exploratory financial-loss model, not a health model.
********************************************************************************/
local ols_rhs c.ln_income c.hh_size c.head_age c.earning_members i.upazila
regress ln_loss `ols_rhs'
estat vif
capture noisily estat hettest
capture noisily estat ovtest
capture noisily estat imtest, white
predict double cooks_d if e(sample), cooksd
predict double leverage if e(sample), hat
predict double student_resid if e(sample), rstudent
predict double ols_residual if e(sample), residuals
gen byte influential=cooks_d>4/e(N) if e(sample)
gen byte high_leverage=leverage>2*e(rank)/e(N) if e(sample)
tab influential high_leverage, missing
capture noisily swilk ols_residual
capture noisily rvfplot, yline(0)
if _rc==0 graph export "`outdir'/figures/ols_residual_fitted.png", replace
capture noisily qnorm ols_residual
if _rc==0 graph export "`outdir'/figures/ols_residual_qnorm.png", replace
regress ln_loss `ols_rhs', vce(robust)
estimates store full_model
estimates save "`outdir'/models/full_model.ster", replace
regress ln_loss `ols_rhs' if financial_extreme==0, vce(robust)
estimates store no_extreme
estimates save "`outdir'/models/no_extreme.ster", replace
regress ln_loss `ols_rhs' if influential==0, vce(robust)
estimates store no_influential
estimates save "`outdir'/models/no_influential.ster", replace
estimates table full_model no_extreme no_influential, b(%9.4f) se(%9.4f) stats(N r2)
estimates restore full_model
save "`outdir'/checkpoints/household_analysis_diagnostics_v2.dta", replace

* Reconstructed old financial bivariate checks (not the later health tests).
pwcorr Avg_minc_Tk Estimated_loss_Tk_ hh_size head_age earning_members dependency_ratio earning_ratio, sig obs
pwcorr ln_income ln_loss hh_size head_age earning_members dependency_ratio earning_ratio, sig obs
spearman Avg_minc_Tk Estimated_loss_Tk_ hh_size head_age earning_members
ttest ln_loss, by(upazila) unequal
ranksum Estimated_loss_Tk_, by(upazila)
tabstat Estimated_loss_Tk_ loss_income_pct, by(upazila) stat(n mean sd p50 min max)

/********************************************************************************
STEP 36.1: REMOVE ONLY THE CONFIRMED TEMPORARY VARIABLE (IF PRESENT)
Unlike the old interactively saved file, the rebuilt pipeline should have
no orphan temporary variable. The input checkpoint remains unmodified.
********************************************************************************/
capture drop __000000
isid hh_id
assert _N==200
describe, short
save "`outdir'/checkpoints/household_analysis_diagnostics_v3.dta", replace

/********************************************************************************
SECTION 6. DESCRIPTIVE AND BIVARIATE ANALYSIS
All descriptive outputs are kept together in this master do-file.
The next subsections cover socioeconomic/flood characteristics, physical health,
skip-pattern validation, and exploratory bivariate tests.
********************************************************************************/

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

/********************************************************************************
STEP 36.4: PHYSICAL HEALTH DESCRIPTIVES AND SKIP-PATTERN VALIDATION
Child illness specific types use 92 illness-reporting households; any illness
uses all 138 eligible households. Women's items have 200 recorded responses;
formal eligibility is not independently verifiable without questionnaire/sex.
********************************************************************************/
local child_named c_diarrhea c_fever c_skin c_respiratory c_malnutrition c_snakebite c_pinkeye
local women_named w_diarrhea w_fever w_skin w_respiratory w_malnutrition w_snakebite w_jointpain w_pinkeye
local child_all `child_named' c_other
local women_all `women_named' w_other
tab child_under_14, missing
tab child_suffer_illness if child_under_14==1, missing
foreach v of local child_all {
    assert inlist(`v',0,1) if child_under_14==1 & child_suffer_illness==1
    assert missing(`v') if child_under_14==0 | child_suffer_illness==0
    tab `v' if child_under_14==1 & child_suffer_illness==1, missing
}
tab w_none, missing
foreach v of local women_all {
    assert inlist(`v',0,1)
    tab `v', missing
}
misstable summarize child_suffer_illness `child_all' `women_all'

/********************************************************************************
STEP 37: BIVARIATE TESTS OF BINARY ILLNESS REPORTING
The tests are exploratory; they are not a variable-selection algorithm.
Export the Pearson p-values and sample sizes, while full expected frequencies
are recorded in the log. No multiple-testing adjustment is applied.
********************************************************************************/
gen byte women_any_illness=1-w_none if inlist(w_none,0,1)
label define illness_lbl 0 "No illness" 1 "Illness reported", replace
label values women_any_illness illness_lbl
label variable women_any_illness "Any reported illness among women"
tab women_any_illness, missing

tempname bpost
tempfile btab
postfile `bpost' str12 group str32 predictor double N chi2 p using "`btab'", replace
foreach v in displacement d_water_contaminated toilet_unusable warning_received Max_fwater_level {
    tab `v' child_suffer_illness if child_under_14==1, row chi2 expected
    post `bpost' ("children") ("`v'") (r(N)) (r(chi2)) (r(p))
}
foreach v in displacement d_water_contaminated toilet_unusable warning_received Max_fwater_level {
    tab `v' women_any_illness, row chi2 expected
    post `bpost' ("women") ("`v'") (r(N)) (r(chi2)) (r(p))
}
postclose `bpost'
preserve
use "`btab'", clear
export delimited using "`outdir'/tables/health_bivariate.csv", replace
restore
save "`outdir'/checkpoints/household_health_analysis_v1.dta", replace

/********************************************************************************
STEP 38: PHYSICAL ILLNESS COUNT CONSTRUCTION AND MODEL-READINESS
Primary outcome counts seven named child / eight named women illness types.
Do not replace ineligible household values with zero.
Other-only illness households have zero named illness types.
********************************************************************************/
egen child_disease_count=rowtotal(`child_named') if child_under_14==1 & child_suffer_illness==1, missing
replace child_disease_count=0 if child_under_14==1 & child_suffer_illness==0
label variable child_disease_count "Number of reported child illness types"
egen women_disease_count=rowtotal(`women_named'), missing
label variable women_disease_count "Number of reported women's illness types"
tab child_disease_count, missing
summarize child_disease_count, detail
tab women_disease_count, missing
summarize women_disease_count, detail
assert missing(child_disease_count) if child_under_14==0
assert inrange(child_disease_count,0,7) if child_under_14==1
assert inrange(women_disease_count,0,8)
count if !missing(child_disease_count)
assert r(N)==138
count if !missing(women_disease_count)
assert r(N)==200
tabstat child_disease_count women_disease_count, statistics(n mean variance sd min max) columns(statistics)
save "`outdir'/checkpoints/household_health_analysis_v2.dta", replace

* Step 38.6: verify every candidate covariate and the estimation universe.
codebook Max_fwater_level displacement d_water_contaminated toilet_unusable warning_received upazila ln_income child_count hh_size
misstable summarize child_disease_count women_disease_count Max_fwater_level displacement d_water_contaminated toilet_unusable ln_income upazila child_count hh_size
count if child_under_14==1 & !missing(child_disease_count,Max_fwater_level,displacement,d_water_contaminated,toilet_unusable,ln_income,upazila,child_count)
assert r(N)==138
count if !missing(women_disease_count,Max_fwater_level,displacement,d_water_contaminated,toilet_unusable,ln_income,upazila,hh_size)
assert r(N)==200
tab child_suffer_illness child_disease_count if child_under_14==1, missing
tab women_any_illness women_disease_count, missing
tab c_other if child_suffer_illness==1 & child_disease_count==0, missing
tab w_other if women_any_illness==1 & women_disease_count==0, missing
assert c_other==1 if child_suffer_illness==1 & child_disease_count==0
assert w_other==1 if women_any_illness==1 & women_disease_count==0
assert child_disease_count==0 if child_under_14==1 & child_suffer_illness==0
assert women_disease_count==0 if women_any_illness==0
tab Max_fwater_level, missing
isid hh_id
assert _N==200
save "`outdir'/household_health_analysis_ready.dta", replace

* Supplemental count including the other illness category (sensitivity only).
egen child_disease_alltypes=rowtotal(`child_all') if child_under_14==1 & child_suffer_illness==1, missing
replace child_disease_alltypes=0 if child_under_14==1 & child_suffer_illness==0
egen women_disease_alltypes=rowtotal(`women_all'), missing
assert missing(child_disease_alltypes) if child_under_14==0
assert child_disease_alltypes>0 if child_under_14==1 & child_suffer_illness==1
assert women_any_illness==(women_disease_alltypes>0)

* Descriptive health table with explicit denominators.
tempname hpost
tempfile htab
postfile `hpost' str32 indicator str55 population double yes_n denominator percent using "`htab'", replace
quietly count if child_under_14==1 & child_suffer_illness==1
local childill=r(N)
quietly count if child_under_14==1
local childn=r(N)
post `hpost' ("child_suffer_illness") ("Eligible child households") (`childill') (`childn') (100*`childill'/`childn')
foreach v of local child_all {
    quietly count if child_under_14==1 & child_suffer_illness==1 & `v'==1
    local y=r(N)
    post `hpost' ("`v'") ("Households reporting child illness") (`y') (`childill') (100*`y'/`childill')
}
quietly count
local wn=r(N)
quietly count if women_any_illness==1
local wy=r(N)
post `hpost' ("women_any_illness") ("All households with recorded women's response") (`wy') (`wn') (100*`wy'/`wn')
foreach v of local women_all {
    quietly count if `v'==1
    local y=r(N)
    post `hpost' ("`v'") ("All households with recorded women's response") (`y') (`wn') (100*`y'/`wn')
}
postclose `hpost'
preserve
use "`htab'", clear
export delimited using "`outdir'/tables/health_descriptive.csv", replace
restore

* Separate numeric-only public dataset. The source remains unchanged.
* Do not publish any original raw research file or private checkpoint.
preserve
capture quietly ds, has(type string)
if _rc==0 {
    local strvars "`r(varlist)'"
    if "`strvars'"!="" drop `strvars'
}
foreach v in start end interview_date respondent interviewer {
    capture drop `v'
}
capture drop _est_*
capture drop __*
isid hh_id
save "`outdir'/household_health_public_synthetic.dta", replace
restore

display as result "Completed through Step 38.6: model-readiness checkpoint saved."
display as text "Expected sample: children=138; women's recorded responses=200."
display as text "Women's eligibility needs questionnaire confirmation before their regression."

/********************************************************************************
STEPS 39–40 (OPTIONAL DRAFTS): POISSON, DIAGNOSTICS AND NB COMPARISON
The three nested models match the next proposed workflow. The default run above
does not estimate them. These regressions are not evidence of observed causal
effects; the outcome is the count of distinct reported illness types.
********************************************************************************/
local shared_rhs ib1.Max_fwater_level i.displacement i.d_water_contaminated i.toilet_unusable
foreach group in child women {
    local runflag=`run_child_poisson'
    local size "child_count"
    local restrict "if child_under_14==1"
    local out "child_disease_count"
    local alt "child_disease_alltypes"
    if "`group'"=="women" {
        local runflag=`run_women_poisson'* `women_eligibility_confirmed'
        local size "hh_size"
        local restrict ""
        local out "women_disease_count"
        local alt "women_disease_alltypes"
    }
    if `runflag' {
        poisson `out' ib1.Max_fwater_level `restrict', vce(robust) irr
        estimates store `group'_model1
        estimates save "`outdir'/models/`group'_model1.ster", replace
        poisson `out' `shared_rhs' `restrict', vce(robust) irr
        estimates store `group'_model2
        estimates save "`outdir'/models/`group'_model2.ster", replace
        poisson `out' `shared_rhs' c.ln_income i.upazila c.`size' `restrict', vce(robust) irr
        estimates store `group'_model3
        estimates save "`outdir'/models/`group'_poisson_adjusted.ster", replace
        estat ic
        capture noisily estat gof
        tempvar mu pearson
        predict double `mu' if e(sample), n
        gen double `pearson'=(`out'-`mu')^2/`mu' if e(sample) & `mu'>0
        quietly summarize `pearson', meanonly
        display as text "Pearson statistic / residual degrees of freedom: " as result r(sum)/(e(N)-e(rank))
        drop `mu' `pearson'
        margins, dydx(*)
        estimates restore `group'_model3
        * Same covariates and outcome; comparison does not force NB selection.
        capture noisily nbreg `out' `shared_rhs' c.ln_income i.upazila c.`size' `restrict', vce(robust) irr
        if _rc==0 {
            if e(converged)==1 {
                estimates store `group'_nbreg
                estimates save "`outdir'/models/`group'_nbreg.ster", replace
                estat ic
                estimates stats `group'_model3 `group'_nbreg
            }
            else display as error "NB model did not converge; not retained."
        }
        * Include other illness in a sensitivity count, not the primary count.
        poisson `alt' `shared_rhs' c.ln_income i.upazila c.`size' `restrict', vce(robust) irr
        estimates save "`outdir'/models/`group'_poisson_alltypes.ster", replace
    }
}

/********************************************************************************
STEPS 41–42 (OPTIONAL DRAFTS): MENTAL HEALTH
The synthetic file does not contain the original full validated PTSD scoring.
Never call the three-item descriptive indicator PTSD.
********************************************************************************/
if `run_distress_proxy' {
    egen distress_c_score=rowtotal(fearful_panic nightmares_cry aggressive_withdrawn) if child_under_14==1, missing
    tempvar c_miss w_miss
    egen `c_miss'=rowmiss(fearful_panic nightmares_cry aggressive_withdrawn)
    replace distress_c_score=. if `c_miss'>0
    egen distress_w_score=rowtotal(anxious_fearful sad_lost_interest stop_worrying), missing
    egen `w_miss'=rowmiss(anxious_fearful sad_lost_interest stop_worrying)
    replace distress_w_score=. if `w_miss'>0
    gen byte distress_proxy_c=distress_c_score>=2 if !missing(distress_c_score)
    gen byte distress_proxy_w=distress_w_score>=2 if !missing(distress_w_score)
    label variable distress_proxy_c "Exploratory child distress; NOT PTSD"
    label variable distress_proxy_w "Exploratory women's distress; NOT PTSD"
    logistic distress_proxy_c c.Max_fwater_level i.displacement i.injured_hh_member c.ln_income i.upazila c.child_count if child_under_14==1, vce(robust)
    estimates save "`outdir'/models/distress_proxy_c.ster", replace
    if `women_eligibility_confirmed' {
        logistic distress_proxy_w c.Max_fwater_level i.displacement i.injured_hh_member c.ln_income i.upazila c.hh_size, vce(robust)
        estimates save "`outdir'/models/distress_proxy_w.ster", replace
    }
}

* Supplemental verified outcomes (only when explicitly enabled).
if `run_validated_ptsd' | `run_longterm_adaptation' {
    if "`supplemental_outcomes'"=="" {
        display as error "Verified synthetic supplemental outcome file is required."
        exit 601
    }
    preserve
    use "`supplemental_outcomes'", clear
    isid hh_id
    local verified "hh_id"
    if `run_validated_ptsd' local verified "`verified' ptsd_c ptsd_w"
    if `run_longterm_adaptation' local verified "`verified' adapt_infra adapt_fin adapt_livelihood"
    keep `verified'
    tempfile verified_data
    save "`verified_data'"
    restore
    merge 1:1 hh_id using "`verified_data'", assert(match) nogen
}
if `run_validated_ptsd' {
    assert inlist(ptsd_c,0,1) if !missing(ptsd_c)
    assert inlist(ptsd_w,0,1) if !missing(ptsd_w)
    logistic ptsd_c i.Max_fwater_level i.displacement c.ln_income i.upazila c.child_count if child_under_14==1, vce(robust)
    estimates save "`outdir'/models/validated_ptsd_c.ster", replace
    if `women_eligibility_confirmed' {
        logistic ptsd_w i.Max_fwater_level i.displacement c.ln_income i.upazila c.hh_size, vce(robust)
        estimates save "`outdir'/models/validated_ptsd_w.ster", replace
    }
}

/********************************************************************************
STEP 43 (OPTIONAL DRAFT): HEALTHCARE ACCESS
Two separate conditional samples: seeking care among ill households, receiving
care among treatment seekers. These do not equal unconditional facility access.
********************************************************************************/
if `run_healthcare_probit' {
    local access_rhs i.Transport_d_flood i.displacement c.ln_income i.upazila
    probit seek_c_treatment `access_rhs' if child_under_14==1 & child_suffer_illness==1, vce(robust)
    estimates save "`outdir'/models/probit_seek_child.ster", replace
    margins, dydx(*)
    probit get_treatment_c `access_rhs' if child_under_14==1 & child_suffer_illness==1 & seek_c_treatment==1, vce(robust)
    estimates save "`outdir'/models/probit_receive_child.ster", replace
    margins, dydx(*)
    if `women_eligibility_confirmed' {
        probit seek_w_treatment `access_rhs' if women_any_illness==1, vce(robust)
        estimates save "`outdir'/models/probit_seek_women.ster", replace
        margins, dydx(*)
        probit get_w_treatment `access_rhs' if women_any_illness==1 & seek_w_treatment==1, vce(robust)
        estimates save "`outdir'/models/probit_receive_women.ster", replace
        margins, dydx(*)
    }
    if `facility99_is_noaccess' {
        gen byte facility_access=inrange(flood_health_facility,1,4) if inlist(flood_health_facility,1,2,3,4,99)
        probit facility_access `access_rhs', vce(robust)
        estimates save "`outdir'/models/probit_facility.ster", replace
        margins, dydx(*)
    }
}

/********************************************************************************
STEPS 44–47 (OPTIONAL DRAFTS): JOINT PROBIT FOR COPING AND IMMEDIATE RECOVERY
Coping and recovery groupings are prior conceptual proposals; confirm them before
use. Actual long-term adaptation requires separate verified outcome data.
cmp is optional/user-installed: ssc install cmp
********************************************************************************/
if `run_joint_coping_recovery' | `run_longterm_adaptation' {
    capture which cmp
    if _rc {
        display as error "cmp is not installed. Joint models skipped. Install separately with: ssc install cmp"
    }
    else {
        cmp setup
        local joint_rhs c.head_age i.saving c.ln_income i.Max_fwater_level i.displacement i.upazila
        if `run_joint_coping_recovery' {
            foreach v of varlist cop_* rec_* {
                assert inlist(`v',0,1)
            }
            egen fin_cop=rowmax(cop_asset cop_formal_loan cop_informal_loan)
            egen liveli_cop=rowmax(cop_migration cop_school cop_offfarm)
            egen rec_infra_group=rowmax(rec_housing rec_elevated rec_livestock)
            egen rec_fin_group=rowmax(rec_asset rec_formal_loan rec_informal_loan rec_savings)
            egen rec_liveli_group=rowmax(rec_job rec_school rec_offfarm rec_help)
            foreach v in fin_cop cop_ate_less cop_food_aid liveli_cop rec_infra_group rec_fin_group rec_liveli_group {
                tab `v', missing
            }
            set seed 20261221
            capture noisily cmp (fin_cop = `joint_rhs') (cop_ate_less = `joint_rhs') (cop_food_aid = `joint_rhs') (liveli_cop = `joint_rhs'), indicators($cmp_probit $cmp_probit $cmp_probit $cmp_probit) vce(robust)
            if _rc==0 {
                if e(converged)==1 {
                    estimates store joint_coping
                    estimates save "`outdir'/models/joint_coping.ster", replace
                    forvalues eq=1/4 {
                        estimates restore joint_coping
                        capture noisily margins, dydx(*) predict(pr eq(#`eq'))
                    }
                }
                else display as error "Joint coping model not converged."
            }
            capture noisily cmp (rec_infra_group = `joint_rhs') (rec_fin_group = `joint_rhs') (rec_liveli_group = `joint_rhs'), indicators($cmp_probit $cmp_probit $cmp_probit) vce(robust)
            if _rc==0 {
                if e(converged)==1 {
                    estimates store joint_recovery
                    estimates save "`outdir'/models/joint_immediate_recovery.ster", replace
                    forvalues eq=1/3 {
                        estimates restore joint_recovery
                        capture noisily margins, dydx(*) predict(pr eq(#`eq'))
                    }
                }
                else display as error "Joint recovery model not converged."
            }
        }
        if `run_longterm_adaptation' {
            foreach v in adapt_infra adapt_fin adapt_livelihood {
                assert inlist(`v',0,1) if !missing(`v')
            }
            capture noisily cmp (adapt_infra = `joint_rhs') (adapt_fin = `joint_rhs') (adapt_livelihood = `joint_rhs'), indicators($cmp_probit $cmp_probit $cmp_probit) vce(robust)
            if _rc==0 {
                if e(converged)==1 {
                    estimates save "`outdir'/models/joint_longterm_adaptation.ster", replace
                }
                else display as error "Joint long-term adaptation model not converged."
            }
        }
    }
}

/********************************************************************************
STEPS 48–50 (FUTURE WORK)
Complete specification review, robustness checks, publication-ready regression
tables and repository documentation only after evaluating the actual model logs
and convergence. Do not claim any optional model has run just from this file.
********************************************************************************/
isid hh_id
assert _N==200
display as result "Master workflow finished. Review log for optional model status."
log close
