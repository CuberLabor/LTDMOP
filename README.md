<h1 align="center">LTDMOP</h1>

<p align="center">
  👋 Welcome to <em>Long-Term Dynamic Multi-Objective Optimization</em>!
</p>

> “真理是简单的，它就是这种东西，让你听到后奇怪当初自己怎么就发现不了它。”
>
> ——《三体》

本文的核心思想其实很简单。**把空间和时间拆开来看，再把时间轴拉长。**

以 D₄ 为例，短时间内，你只会看到曲线在一个区域里上下振荡。再看一会儿，它会跳到另一个区域，继续振荡。再等等，它又跳回来了！

**What changes if we watch for longer?** Separate the spatial and temporal dynamics, then extend the time horizon. In D₄, a short glimpse shows a simple oscillation. Watch long enough and you’ll see it switch back and forth between two regions.

### 🎬 See it in motion · 核心思想演示

**English · 3:37**　[▶ Watch the demo](docs/LTDMOP.en.mp4)

**中文版 · 3:37**　[▶ 观看演示](docs/LTDMOP.zh.mp4)

## Repository Contents

This repository builds on [PlatEMO](https://github.com/BIMK/PlatEMO) v4.8, included here.

- [**LTD-SC**](Problems/Multi-objective%20optimization/LTD-SC) · Six benchmark problems (LTD-SC0–LTD-SC5). Compare LTD-SC1–LTD-SC5 to see what changes when only the temporal dynamics vary.
- [**LTD**](Problems/Multi-objective%20optimization/LTD) · Five long-term dynamic benchmark problems (LTD1–LTD5).
- [**SF-LTDMOEA**](Algorithms/Multi-objective%20optimization/SF-LTDMOEA) · The MATLAB implementation of the proposed algorithm.

## Requirements

- MATLAB (tested with R2023a on Windows)
- Statistics and Machine Learning Toolbox
- Deep Learning Toolbox

You can run the algorithm on a CPU. Parallel Computing Toolbox is optional for parallel experiments or GPU acceleration with a compatible GPU.

## How to Run

1. In MATLAB, set **Current Folder** to the directory containing [`platemo.m`](platemo.m).
2. Type `platemo` in the **Command Window** and press **Enter**.
3. Select **SF-LTDMOEA** and **LTD-SC4**, then click **Start** to try the D₄ example from the video.

For screenshots, see [How to Run](docs/How-to-Run.md). To explore other settings, see the [Parameter Guide](docs/Parameter-Guide.md).

---

💬 如有问题，欢迎交流！ · Questions or ideas? [dj.@st.gxu.edu.cn](mailto:dj.@st.gxu.edu.cn)
