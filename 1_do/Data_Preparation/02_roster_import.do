
/*******************************************************************************
Project: Flood Household Data Analysis
File: 02_roster_import.do
Purpose: Import and inspect household roster data
Software: Stata 15
*******************************************************************************/

version 15.0
clear all
set more off

* Import raw household roster dataset
import delimited "0_data/raw/synthetic_household_roster.csv", clear varnames(1)

* Inspect roster data
describe
codebook
summarize

* Check missing values
misstable summarize

* Check duplicate records
duplicates report

* Save imported roster dataset
save "0_data/processed/roster_imported.dta", replace

display "Roster data import completed successfully."
