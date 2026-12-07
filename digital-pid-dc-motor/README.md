# Digital PID control of a DC motor

Simon Fraser University MSE 481 team project. We modeled DC motor speed in MATLAB, discretized the plant with a zero-order hold, and evaluated PID performance and pole locations at six sampling intervals.

The ideal Tustin PID gave an unstable closed-loop pole at all six tested sampling intervals. Adding a derivative filter stabilized the simulated loop and met the settling-time, overshoot, and steady-state error targets across those tests.

| Controller at a 50 ms sampling interval | Largest pole magnitude | Settling time | Overshoot |
| --- | ---: | ---: | ---: |
| Ideal Tustin PID | 1.176 | — | — |
| PID with derivative filter | 0.890 | 0.600 s | 2.54% |

![Response comparison for ideal and filtered PID at the tested sampling intervals](plots/05_Task2_Filtered_PID_Improvement.png)

## Run the study

Open this folder in MATLAB with Control System Toolbox and run [run_all.m](run_all.m). The scripts build the plant model, compare step responses, and generate the pole and root-locus analyses.

- [Demo video](Video_Demo.mp4)
- [Detailed technical notes](Technical_Notes.txt) and [course project brief](DC_Motor_Digital_Control_Brief.pdf)
- [Assigned PID results](Task_2_Assigned_PID_Results.csv), [filtered PID results](Task_2_Filtered_PID_Results.csv), and [stability results](Task_3_Stability_Results.csv)
- [Transients, plant models, and stability plots](plots/)

[Engineering portfolio](../readme.md)
