#!/bin/bash

# Create links to ERA5 climatology forcing files 
#   Leap years have an extra day
#   This script will link the leap year 2004 to other leap years
#   and link non-leap year 2005 to other non-leap years

dataDir='/work/n02/n02/breed/UaMITgcm/Ua_InputData/ERA5/6hrAverages_yearly/'


# list of Non leap years (e.g., every year from 2021 to 2050, except every 4th year)

# for TARGETYEAR in $(seq 2021 2050); do
for TARGETYEAR in $(seq 1985 1990); do
    # if (( (year - 2020) % 4 != 0 )); then
    if (( (TARGETYEAR - 1984) % 4 != 0 )); then
        ln -fs ${dataDir}ERA5_mean6hr_lwdown_2005 ERA5_mean6hr_lwdown_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_swdown_2005 ERA5_mean6hr_swdown_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_apressure_2005 ERA5_mean6hr_apressure_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_precip_2005 ERA5_mean6hr_precip_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_aqh_2005 ERA5_mean6hr_aqh_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_atemp_2005 ERA5_mean6hr_atemp_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_uwind_2005 ERA5_mean6hr_uwind_$TARGETYEAR
        ln -fs ${dataDir}ERA5_mean6hr_vwind_2005 ERA5_mean6hr_vwind_$TARGETYEAR
    fi
done



# list of Leap years (e.g., every 4 years from 2024 to 2050)

# for TARGETYEAR in $(seq 2024 4 2050); do
for TARGETYEAR in $(seq 1988 4 1990); do
    ln -fs ${dataDir}ERA5_mean6hr_lwdown_2004 ERA5_mean6hr_lwdown_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_swdown_2004 ERA5_mean6hr_swdown_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_apressure_2004 ERA5_mean6hr_apressure_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_precip_2004 ERA5_mean6hr_precip_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_aqh_2004 ERA5_mean6hr_aqh_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_atemp_2004 ERA5_mean6hr_atemp_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_uwind_2004 ERA5_mean6hr_uwind_$TARGETYEAR
    ln -fs ${dataDir}ERA5_mean6hr_vwind_2004 ERA5_mean6hr_vwind_$TARGETYEAR
done