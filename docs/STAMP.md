# Stamp

Visible stamp: **v0.25.0-neuron**

The same text is `AI_Amplifier.Version.Version_Text`, the yellow badge in
`web/template.html`, `version.txt`, and the line printed by `bin/hello`.
The Alire crate version is `0.25.0-neuron` (the stamp without the leading
`v`, because Alire versions are semver).

**Live page:** https://robertboettchersf.github.io/ada-ai-amplifier/?v=0.25.0-neuron

**Guide:** [docs/HOWTO.md](HOWTO.md). The page links there. It is the install path, a walkthrough that adds leaky ReLU, and the code tour.

`.github/workflows/pages.yml` builds `site/` and deploys it with GitHub
Actions. The query is the cache bust. `version.txt` is published next to
the page.
