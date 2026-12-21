
/*******************************************************************************
Project: Flood Household Data Analysis
File: 01_data_cleaning.do
Purpose: Data import and initial inspection
Software: Stata 15
Data: Synthetic household survey dataset
*******************************************************************************/

version 15.0
clear all
set more off
capture log close

* Project information
display "Flood Household Data Analysis"
display "Data import and inspection started."

* Import household-level raw dataset
import delimited "0_data/raw/synthetic_household_main.csv", clear varnames(1)

* Initial data inspection
describe
codebook
summarize

* Check missing values
misstable summarize

* Check duplicate observations
duplicates report

* Save imported dataset
save "0_data/processed/household_main_imported.dta", replace

display "Initial data import completed successfully."
