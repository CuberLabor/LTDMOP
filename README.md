<h1 align="center">LTDMOP</h1>

<p align="center">
  👋 Welcome to <em>Long-Term Dynamic Multi-Objective Optimization</em>!
</p>

<p align="center">
  <a href="#zh">Jump to the Chinese version ↓</a>
</p>

> “Truth is simple. Once you hear it, you wonder how you could have missed it all along.”
>
> — Liu Cixin, *The Three-Body Problem* (our translation)

## What if we watch a little longer?

Watch the purple curve in D₄. At first, it just oscillates in a narrow band. Then it drops into a second band and keeps oscillating. Wait a little longer and it jumps back up.

That’s the idea behind LTDMOP. **Separate the spatial and temporal dynamics, then extend the time horizon.** A longer view reveals patterns we might miss in a short experiment.

🎬 [**Watch the English demo**](docs/LTDMOP.en.mp4) · 3:37 · The D₄ example starts at **2:23**.

## Repository Contents

This repository includes [PlatEMO](https://github.com/BIMK/PlatEMO) v4.8 and the following benchmarks and algorithm.

- [**LTD-SC**](Problems/Multi-objective%20optimization/LTD-SC) — Six benchmark problems (LTD-SC0–LTD-SC5). Compare LTD-SC1–LTD-SC5 to explore different temporal patterns while keeping the spatial dynamics fixed.
- [**LTD**](Problems/Multi-objective%20optimization/LTD) — Five long-term dynamic multi-objective optimization problems (LTD1–LTD5).
- [**SF-LTDMOEA**](Algorithms/Multi-objective%20optimization/SF-LTDMOEA) — The MATLAB implementation of the algorithm proposed in the paper.

## Requirements

- MATLAB (tested with R2023a on Windows)
- Statistics and Machine Learning Toolbox
- Deep Learning Toolbox

You can run the algorithm on a CPU. Parallel Computing Toolbox is optional for parallel experiments or GPU acceleration with a compatible GPU.

## How to Run

1. Download and extract the repository. In MATLAB, set **Current Folder** to the folder containing [`platemo.m`](platemo.m).
2. Type `platemo` in the **Command Window** and press **Enter**.
3. Select **SF-LTDMOEA** and **LTD-SC4**, then click **Start** to try the D₄ example from the video.

See the [illustrated walkthrough](docs/How-to-Run.md) for screenshots or the [parameter guide](docs/Parameter-Guide.md) to adjust your experiment.

💬 Questions or ideas? Get in touch at [dj.@st.gxu.edu.cn](mailto:dj.@st.gxu.edu.cn).

---

<a name="zh"></a>

<h1 align="center">长期动态多目标优化</h1>

<p align="center">
  👋 欢迎来到长期动态多目标优化的世界！
</p>

> “真理是简单的，它就是这种东西，让你听到后奇怪当初自己怎么就发现不了它。”
>
> ——刘慈欣《三体》

## 再多看一会儿，会发现什么？

看看 D₄ 那条紫色曲线。起初，它只在一小段范围内上下振荡。再看一会儿，它突然跳到下方，在那里继续振荡。再等等，它又跳回来了！

本文的核心思想其实很简单。**把空间和时间拆开来看，再把时间轴拉长。** 这样一来，短时间内看不出的变化规律就显现出来了。

🎬 [**观看中文版演示**](docs/LTDMOP.zh.mp4) · 全长 3 分 37 秒 · D₄ 的例子从 **2 分 23 秒** 开始。

## 仓库内容

本仓库基于 [PlatEMO](https://github.com/BIMK/PlatEMO) 4.8 版开发，已包含运行所需的平台代码、两套测试问题和一个算法。

- [**LTD-SC**](Problems/Multi-objective%20optimization/LTD-SC) — 共 6 个测试问题（LTD-SC0 至 LTD-SC5）。对比 LTD-SC1 至 LTD-SC5，可以在空间动态保持不变的情况下，观察不同时间规律带来的影响。
- [**LTD**](Problems/Multi-objective%20optimization/LTD) — 共 5 个长期动态多目标优化测试问题（LTD1 至 LTD5）。
- [**SF-LTDMOEA**](Algorithms/Multi-objective%20optimization/SF-LTDMOEA) — 本文所提算法的 MATLAB 实现。

## 运行环境

- MATLAB（已在 Windows 系统的 R2023a 版本上测试）
- 统计与机器学习工具箱
- 深度学习工具箱

使用中央处理器即可运行算法。如需并行实验或使用兼容的显卡加速，可另行安装并行计算工具箱。

## 如何运行

1. 下载并解压本仓库，在 MATLAB 中将“当前文件夹”切换到 [`platemo.m`](platemo.m) 所在的目录。
2. 在“命令行窗口”输入 `platemo`，按回车键。
3. 选择算法 **SF-LTDMOEA** 和测试问题 **LTD-SC4**，点击图下方的“开始”按钮，就能试一试视频里的 D₄ 示例。

需要界面截图时，可以查看[图文运行指南](docs/How-to-Run.md)。想调整实验设置，可以查看[参数说明](docs/Parameter-Guide.md)。两份指南均为英文。

💬 如有问题，欢迎交流！[dj.@st.gxu.edu.cn](mailto:dj.@st.gxu.edu.cn)

[返回顶部 ↑](#ltdmop)
