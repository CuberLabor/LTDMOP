# How to Run

Download and extract the repository. In MATLAB, set the **Current Folder** to the folder containing [platemo.m](../platemo.m). Choose either method below to run one experiment.

## Method 1 — Use the MATLAB Command Window

1. Type `platemo` in the **Command Window** and press **Enter**.
2. Click **Start** below the plot.

## Method 2 — Right-click the file

1. In MATLAB’s **Current Folder** panel, right-click `platemo.m` and select **Run** (the highlighted **F9** menu item).

   ![MATLAB context menu with the Run command highlighted](run-platemo.png)

2. In the left panel, select **SF-LTDMOEA** under **Algorithms** and a test problem under **Problems**. The example below uses **LTD-SC0**. Adjust the values under **Parameter setting** if needed, then click **Start** below the plot.

   ![PlatEMO with SF-LTDMOEA and LTD-SC0 selected, showing the parameter fields and the Start button](start-experiment.png)

The plot updates during the run. When the progress bar reaches **100%**, the experiment is complete. With the default settings, the counter reads **100000 evaluations**.

[Requirements](../README.md#requirements) · [Parameter Guide](Parameter-Guide.md)
