# Parameter Guide

[How to Run](How-to-Run.md) walks you through one experiment. This guide explains how to change the experiment and read the results.

![PlatEMO Test Module with SF-LTDMOEA, LTD1 and the default parameters](platemo.png)

## Select an algorithm and a problem

The left panel filters the lists under **Algorithms** and **Problems**. If either list is empty, restore these selections and turn off any other filters.

| Filter group | Select | Meaning |
| --- | --- | --- |
| Number of objectives | **multi** | Problems with two or three objectives |
| Encoding scheme | **real** | Real-valued decision variables |
| Special difficulties | **dynamic** | Problems that change over time |

With these filters, the lists show **1 / 1** algorithm and **11 / 11** problems. Select **SF-LTDMOEA** and a problem. The blue and orange headings in **Parameter setting** identify the active algorithm and problem.

| Problem in the GUI | MATLAB class | Objectives (`M`) | Default variables (`D`) |
| --- | --- | ---: | ---: |
| LTD1–LTD4 | `LTD1`–`LTD4` | 2 | 10 |
| LTD5 | `LTD5` | 3 | 12 |
| LTD-SC0–LTD-SC5 | `LTDSC0`–`LTDSC5` | 2 | 10 |

The LTD-SC problems share the same spatial structure and use different temporal patterns. The LTD problems vary both the spatial structure and the temporal pattern.

## Algorithm parameters

| Parameter | Default | Effect |
| --- | ---: | --- |
| `K` | 7 | Number of clusters used to describe the population. Choose an integer from 1 to `N`. |
| `alph` | 0.09 | Fraction of the population predicted **per cluster**. Each cluster contributes `round(alph * N)` individuals. |

With the defaults, the long-term predictor generates **63** individuals (7 clusters × 9), the short-term strategy generates **20**, and random sampling supplies the remaining **17**. The first environmental change uses partial reinitialization. Until the predictor is trained, the short-term strategy also uses the long-term allocation.

If the requested allocations exceed the population size, reduce `K` or `alph`. The settings must satisfy `K * round(alph * N) + round(0.2 * N) <= N`.

## Problem parameters

| Parameter | Default | Effect |
| --- | ---: | --- |
| `N` | 100 | Population size. Use an integer greater than `M`. |
| `M` | 2 or 3 | Number of objectives. The field is editable. Each benchmark sets its actual objective count at initialization, as shown in the table above. |
| `D` | 10 or 12 | Number of decision variables. Use an integer at least as large as `M`. |
| `taut` | 10 | Generations per environment. A smaller positive integer makes the environment change more often. |
| `nt` | 10 | Positive time scale. For environment index `k` starting at zero, the time coordinate is `t = k / nt`. |
| `maxIter` | 1000 | Generation budget. Use a positive integer. The initial environment receives 20 additional warm-up generations. |

### How long is a run?

The run covers `ceil(maxIter / taut)` environments. The evaluation counter uses `N * maxIter`. The extra warm-up generations and change responses are excluded from this budget.

| Goal | `taut` | `maxIter` | Environments |
| --- | ---: | ---: | ---: |
| Quick check | 10 | 100 | 10 |
| Default run | 10 | 1000 | 100 |
| Long run | 10 | 10000 | 1000 |

The gated recurrent unit (GRU) first trains at the 32nd environmental change. It then updates every 32 changes. The default run includes training at change 32 and updates at changes 64 and 96. A quick check ends before the first training step.

LTD1, LTD2, LTD-SC1 and LTD-SC2 use a finite table of digits of π. Keep runs on these problems within 1,666 environments.

## Test Module

Use this module to watch one run at a time.

| Control | What it does |
| --- | --- |
| **Start**, **Pause**, **Continue**, **Stop** | Start a run, pause and resume it, or end it early. |
| **Result display** | Switch between objective values, decision variables, the true Pareto front and performance metrics. |
| **Progress slider** | Review saved populations. At 100%, the final archive contains the last population from each environment. |
| **Result selection** | Choose a previous run and inspect its settings, runtime or a metric value. |
| **Save** | Export the best solutions or all solutions at the selected position. Choose **Save all solutions** at 100% to export the full archive. |

In two-objective plots, successive environments are offset by 0.1 on both axes so their fronts are easier to distinguish. Exported values retain the original coordinates.

For **IGD** (inverted generational distance), lower values are better. For **HV** (hypervolume), higher values are better. At the end of a run, the benchmark computes each metric separately for each environment and reports the mean.

## Experiment Module

Use this module to repeat runs or evaluate several problems. Select each problem you want to add. To remove one, open the menu on its orange heading and choose **Delete**.

| Control | Default | What it does |
| --- | --- | --- |
| **Number of runs** | 30 | Sets the number of runs per problem. Enter 1 for a single run on each selected problem. |
| **Number of results** | 1 | Sets how many population snapshots to retain per run. With 1, only the final archive is saved. |
| **File path** | `Data/Setting.mat` | Stores the experiment settings. Use the **…** button to load a saved settings file. |
| **Parallel execution** | Off | Runs experiments on multiple workers. Requires Parallel Computing Toolbox. |

Click **Start** to run the batch. The table initially shows the number of completed runs. Use the menus above the table to select a metric and a summary such as **Mean (STD)** or **Median (IQR)**. The **N**, **M**, **D** and **FE** buttons show or hide columns. The statistical tests compare algorithms and do not apply to a single algorithm.

Results are stored by default in `Data/SF_LTDMOEA/`. PlatEMO reuses matching runs already in that folder. To collect a fresh batch with the same settings, set **File path** to a settings file in a different directory.

## MATLAB command line

Run the default experiment without opening the GUI.

```matlab
[X,F,C] = platemo('problem',@LTD1);
```

To specify all eight parameters, use `{algorithm,K,alph}` and `{problem,taut,nt,maxIter}`.

```matlab
[X,F,C] = platemo('algorithm',{@SF_LTDMOEA,7,0.09}, ...
    'problem',{@LTD5,10,10,1000},'N',100,'M',3,'D',12);
```

`X`, `F` and `C` contain decision variables, objective values and constraint values. Every block of `N` rows represents one environment in chronological order. The default LTD1 run returns 10,000 rows.

When constructing a problem directly, keep the original argument order, for example `LTD1('parameter',{10,10,0,1000})`. The third argument is the starting generation, `starIter`, which is zero in this release. The GUI supplies it automatically.

Run `smoke_test` in the Command Window to check all 11 problems with short runs.

## Acknowledgements

The platform is adapted from [PlatEMO](https://github.com/BIMK/PlatEMO), copyright © 2024 BIMK Group. Its source files retain the original research-use and acknowledgement notices. Publications using the platform should acknowledge PlatEMO and cite the following work.

Ye Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin. “PlatEMO: A MATLAB Platform for Evolutionary Multi-Objective Optimization [Educational Forum].” *IEEE Computational Intelligence Magazine*, 12(4), 73–87, 2017.

The cluster assignment routine is Yi Cao's Munkres implementation. Its [license](../Algorithms/Multi-objective%20optimization/SF-LTDMOEA/private/license.txt) is included alongside the code.
