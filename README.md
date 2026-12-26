<h1 align="center">LTDMOP</h1>

<p align="center">
  👋 Welcome to <em>Long-Term Dynamic Multi-Objective Optimization</em>!
</p>

<p align="center">
  <a href="#zh">Jump to the Chinese version ↓</a>
</p>

> “The truth is simple. It’s the kind of thing that, once you hear it, you’ll wonder why you didn’t come up with it yourself.”
>
> — Cixin Liu, *The Dark Forest*, translated by Joel Martinsen

The core idea is simple: existing research on dynamic multi-objective optimization (DMOP) typically considers relatively short time horizons. **This study extends the temporal dimension of DMOP to explore the characteristics of long-term environmental evolution and their impact on algorithm performance.**

### 🎬 Illustration of the Core Idea

https://github.com/user-attachments/assets/8d275e82-15b9-40a4-90e9-08c8a41b1e0e

🎬 [**Video file location**](docs/LTDMOP.en.mp4)

## Repository Contents

This repository includes [PlatEMO](https://github.com/BIMK/PlatEMO) v4.8 and the following benchmarks and algorithm.

- [**LTD-SC**](Problems/Multi-objective%20optimization/LTD-SC) — Six benchmark problems (LTD-SC0–LTD-SC5). Compare LTD-SC1–LTD-SC5 to explore different temporal patterns while keeping the spatial dynamics fixed.
- [**LTD**](Problems/Multi-objective%20optimization/LTD) — Five long-term dynamic multi-objective optimization problems (LTD1–LTD5).
- [**SF-LTDMOEA**](Algorithms/Multi-objective%20optimization/SF-LTDMOEA) — The MATLAB implementation of the algorithm proposed in the paper.

## Requirements

- MATLAB (tested with R2023a on Windows)
- Statistics and Machine Learning Toolbox
- Deep Learning Toolbox

## How to Run

1. Download and extract the repository. In MATLAB, set **Current Folder** to the folder containing [`platemo.m`](platemo.m).
2. Type `platemo` in the **Command Window** and press **Enter**.
3. Select **SF-LTDMOEA** and **LTD-SC4**, then click **Start** to try the D₄ example from the video.

See the [illustrated guide](docs/How-to-Run.md) for detailed instructions and the [parameter guide](docs/Parameter-Guide.md) for experiment settings.

💬 For questions or further discussion, please contact [dj.@st.gxu.edu.cn](mailto:dj.@st.gxu.edu.cn).

---

<a name="zh"></a>

<h1 align="center">长期动态多目标优化</h1>

<p align="center">
  👋 欢迎来到长期动态多目标优化的世界！
</p>

> “真理是简单的，它就是这种东西，让你听到后奇怪当初自己怎么就发现不了它。”
>
> ——刘慈欣《三体Ⅱ·黑暗森林》

核心思想是简单的：现有动态多目标优化（DMOP）研究所考虑的时间范围相对有限。**本研究拓展 DMOP 的时间维度，探索长期环境演化特征及其对算法性能的影响。**

### 🎬 核心思想演示

https://github.com/user-attachments/assets/77c6d8a7-6e30-42c7-b193-3a12622ab8e9

🎬 [**视频文件位置**](docs/LTDMOP.zh.mp4)

## 仓库内容

本仓库基于 [PlatEMO](https://github.com/BIMK/PlatEMO) 4.8 版开发，已包含运行所需的平台代码、两套测试问题和一个算法。

- [**LTD-SC**](Problems/Multi-objective%20optimization/LTD-SC) — 共 6 个测试问题（LTD-SC0 至 LTD-SC5）。对比 LTD-SC1 至 LTD-SC5，可以在空间动态保持不变的情况下，观察不同时间规律带来的影响。
- [**LTD**](Problems/Multi-objective%20optimization/LTD) — 共 5 个长期动态多目标优化测试问题（LTD1 至 LTD5）。
- [**SF-LTDMOEA**](Algorithms/Multi-objective%20optimization/SF-LTDMOEA) — 本文所提算法的 MATLAB 实现。

## 运行环境

- MATLAB（已在 Windows 系统的 R2023a 版本上测试）
- 统计与机器学习工具箱
- 深度学习工具箱

## 如何运行

1. 下载并解压本仓库，在 MATLAB 中将“当前文件夹”切换到 [`platemo.m`](platemo.m) 所在的目录。
2. 在“命令行窗口”输入 `platemo`，按回车键。
3. 选择算法 **SF-LTDMOEA** 和测试问题 **LTD-SC4**，点击图下方的“开始”按钮，就能试一试视频里的 D₄ 示例。

运行步骤详见[图文运行指南](docs/How-to-Run.md)，实验参数详见[参数说明](docs/Parameter-Guide.md)。

💬 如有问题，欢迎交流！[dj.@st.gxu.edu.cn](mailto:dj.@st.gxu.edu.cn)

[返回顶部 ↑](#ltdmop)
