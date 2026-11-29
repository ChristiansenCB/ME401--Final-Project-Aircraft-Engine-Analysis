# Thermodynamic Analysis and Optimization of Aircraft Engines for High-Altitude Sustained Flight

## Project Information
- Course: ME 401 – Engineering Systems and Applications
- University: Boise State University
- Semester: Fall 2026
- Project Track: Thermodynamic Cycle Comparison

## Project Overview

The purpose of this project is to investigate the effects of altitude and thermodynamic operating parameters on aircraft engine performance. A computational model was developed in MATLAB to compare aircraft engine configurations and evaluate opportunities for improving high-altitude performance.

## Aircraft Engines Evaluated

- Lycoming IO-360-A1B6
- Austro AE300
- Pratt & Whitney PT6E-67XP

## Thermodynamic Cycles Evaluated

- Otto Cycle
- Diesel Cycle
- Dual Cycle
- Brayton Cycle

## Computational Model

The MATLAB program performs the following analyses:

- Atmospheric modeling from 0 to 60,000 feet
- Available engine power estimation
- Engine power retention
- Estimated brake-specific fuel consumption
- Estimated hourly fuel consumption
- Ideal thermodynamic cycle efficiency
- Net specific work
- Compression ratio optimization
- Compressor pressure ratio optimization
- Maximum cycle temperature analysis
- Internal model verification

## How to Run the Program

1. Download Aircraft_Engine_Analysis.m.
2. Open the file in MATLAB.
3. Locate the user input section at the beginning of the program.
4. Modify the selected altitude or other input parameters if desired.
5. Click Run.
6. Review the numerical results in the Command Window and the eight generated figures.

## Default Input Parameters

| Parameter | Value |
|---|---:|
| Selected altitude | 15,000 ft |
| Altitude range | 0–60,000 ft |
| Altitude increment | 500 ft |
| Compression ratio | 9 |
| Compressor pressure ratio | 9 |
| Heat input | 1,200 kJ/kg |
| Specific heat ratio | Approximately 1.4 |

## Key Findings

At 15,000 feet, the modeled engine power retention was:

| Engine | Power Retention |
|---|---:|
| Lycoming IO-360-A1B6 | 62.95% |
| Austro AE300 | 87.29% |
| Pratt & Whitney PT6E-67XP | 100.00% |

The turbocharged diesel configuration demonstrated a favorable balance between estimated fuel consumption and power retention. The turboprop configuration demonstrated the highest modeled available power.

The Otto cycle achieved the highest ideal thermal efficiency within the investigated parameter ranges, while the Dual cycle demonstrated a favorable balance between theoretical efficiency and peak operating temperature.

## Model Limitations

The thermodynamic cycles are based on ideal air-standard assumptions. Engine power and fuel consumption curves are illustrative estimates and have not been validated against manufacturer performance maps.

The model does not incorporate aircraft-specific aerodynamic characteristics and therefore cannot independently determine the maximum sustainable flight altitude.

## Software Requirements

- MATLAB

## AI Usage

Artificial intelligence was used to assist with project planning, MATLAB code development, debugging, technical writing, and interpretation of results. Additional details are provided in the AI usage documentation.

## Disclaimer

This project was developed for educational purposes and preliminary engineering analysis. The results are not intended for aircraft certification, operational flight planning, or safety-critical engineering decisions.
