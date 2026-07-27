# How to create a paper.typ file to export to pdf

Using `zensical.toml` as a guide, copy all md files to the pandoc folder.

The following pandoc command puts them in order. Check this each time.

```bash
pandoc index.md voting.md nz.md online.md nz_online.md international.md research.md state_nz.md disabled.md overseas.md integration.md more.md less.md booth.md already.md cloud.md crypto.md other.md threat.md risks.md overview.md references.md glossary.md -t typst -o paper.typ
```
