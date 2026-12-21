# Optimal Energy Management with Microgrid Example
This example shows how optimization can be combined with forecast data to operate an Energy Management System (EMS) for a microgrid.

Two styles of EMS are demonstrated in the "microgrid_WithESSOpt.slx" model:
- Heuristic approach using State Machine Logic (Stateflow)
- Optimization-based approach to minimize cost subject to operational constraints

[![View Microgrid Energy Management System (EMS) using Optimization on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/73139-microgrid-energy-management-system-ems-using-optimization)
[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=jonlesage/Microgrid-EMS-Optimization)

## Getting Started

The slides, "EMS_Optimization_Formulation.pdf", walk through the formulation of the optimization problem and the assumptions that were made. Additionally, a video walkthrough of this example can be found here: https://www.mathworks.com/support/search.html/videos/energy-storage-optimization-1572452905678.html

To run this demo:
1. Extract the files to a directory and navigate to that folder in MATLAB
2. Open the "microgrid_WithESSOpt.slx" model. This model should automatically add the "Resources" folder to the path
3. Run the model in either Heuristic or Optimization mode using the slider
4. The MATLAB only folder shows the optimization routine with just MATLAB code (no physical model for verification)

### Battery energy accounting

The optimizers return `N` power commands and `N` start-of-step battery energy
values, with `Ebatt(1) = Einit`. Positive battery power discharges storage.
The energy after the last command is `Ebatt(end) - dt*Pbatt(end)`. This terminal
energy is also constrained by `Emin`/`Emax` and used for the `FinalWeight`
reward, so the final command cannot consume or store unaccounted energy.

Run the optimizer regression tests with `runtests('tests')`. They require
MATLAB and Optimization Toolbox, but do not require running the physical
microgrid model.

## Toolbox Requirements
- MATLAB
- Optimization Toolbox
- Simulink
- Simscape
- Simscape Electrical
- Stateflow
