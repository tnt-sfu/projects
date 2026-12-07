# Precision agriculture in QGIS

Simon Fraser University MSE 460 project. I divided a simulated corn field into 32 cells of 100 m by 100 m and used QGIS to map soil nutrients, fertilizer and seeding inputs, moisture-adjusted yield, and modeled net profit.

![Map of simulated net profit across the 32-cell field](Net_Profit_Map.png)

## Open the project

Open [project460.qgz](project460.qgz) in QGIS with the included GeoPackage and CSV files in the same folder. The saved project includes nine layers, from the field boundary and nutrient samples to the joined inputs, yield, and net-profit grid.

The [workflow notes](Workflow_Notes.txt) explain the nutrient and seeding calculations, the 15.5% reference moisture adjustment, and the cost and revenue assumptions. Regenerating the soil and yield samples requires the original course simulation helper. The [course project brief](Precision_Agriculture_Project_Brief.pdf) describes those inputs and steps.

[Engineering portfolio](../readme.md)
