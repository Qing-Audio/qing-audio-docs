# Qing Audio — Project Directory

<!-- start elevator-pitch -->
# Qing Audio

A concise overview of public **Qing Audio** applications, audio plug-ins, and distribution repositories — designed as a quick introduction without digging into internal details.

- **Site:** <https://qing-audio.github.io/qing-audio-docs/>
- **GitHub Organization:** <https://github.com/Qing-Audio>

::::{grid} 1 2 2 2
:gutter: 3

:::{grid-item-card} Audio Applications & Plug-ins
:link: 00-projects/index
:link-type: doc

Browse released Windows and macOS audio tools: managers, hosts, analyzers, dynamics plug-ins, and recording prompters.
:::

:::{grid-item-card} Distribution & Release Catalog
:link: 01-distribution/index
:link-type: doc

Public release feeds and client bootstrap repositories that deliver Qing Audio installers.
:::

::::
<!-- end elevator-pitch -->

## Build Locally

Built with Sphinx + Furo (`brucekomike/furo-embeded` template):

```bash
cd docs
python -m pip install -r requirements.txt
make html
```
