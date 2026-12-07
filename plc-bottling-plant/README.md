# PLC bottling plant simulation

Simon Fraser University team project for MSE 481 / MSE 895. We implemented the ladder logic for a simulated bottling line in LogixPro, coordinating bottle inspection, filling, capping, sorting, and scrap handling.

## Control design

- 32-bit shift registers carry bottle size and damage flags from the entry sensor to downstream stations.
- The main, divert, and scrap conveyors coordinate with the process stations and the shared production display.
- The program tracks small bottles, large bottles, scrap bottles, and completed scrap boxes.

The [engineering report](Bottling_Plant_Report.pdf) records **25 of 25 functional requirements passing in simulation** and traces them to the implementing rungs and data structures.

## Project files

- [Demonstration with English subtitles](Bottling_Plant_Demo.mp4)
- [LogixPro ladder program](Bottling_Plant.rsl)
- [Course project brief](Bottling_Plant_Project_Brief.pdf)

Open the RSL program in LogixPro with the Bottle Line simulation. The report includes the I/O map, memory allocation, test cases, and complete ladder logic appendix.

[Engineering portfolio](../readme.md)
