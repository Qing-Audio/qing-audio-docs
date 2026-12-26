# Qing Audio — Project Directory

<!-- start elevator-pitch -->
# Qing Audio

A concise overview of publicly released **Qing Audio** applications, audio plug-ins, distribution repositories, and technology stack guidance — plus a status note for **QQ-Daddy** while its distribution is being reworked.

- **Site:** <https://qing-audio.github.io/qing-audio-docs/>
- **GitHub Organization:** <https://github.com/Qing-Audio>
- **Language / 语言:** **English** · <a href="zh_CN/index.html">简体中文</a>

::::{grid} 1 2 2 3
:gutter: 3

:::{grid-item-card} Audio Applications & Plug-ins
:link: 00-projects/index
:link-type: doc

Overview of released Windows and macOS audio tools, plus the distribution status note for QQ-Daddy.
:::

:::{grid-item-card} Distribution & Release Catalog
:link: 01-distribution/index
:link-type: doc

Public release feeds and client bootstrap repositories that deliver Qing Audio installers.
:::

:::{grid-item-card} Tech Stack Selection Guide
:link: 02-tech-stack/index
:link-type: doc

How Qing Audio chooses desktop, plug-in, ML/pitch, packaging, mirror, and CI stacks.
:::

::::
<!-- end elevator-pitch -->

## Build Locally

Built with Sphinx + Furo (`brucekomike/furo-embeded` template), English at `/` and Simplified Chinese at `/zh_CN/`:

```bash
cd docs
python -m pip install -r requirements.txt
sphinx-build -b html source build/html -W
sphinx-build -b html source_zh_CN build/html/zh_CN -W
```
