# Markdown::Render 2.1.2

Released December 11, 2026

This release expands Markdown::Render from a Markdown enrichment and HTML
rendering utility into a documentation processing toolkit with optional
POD-to-Markdown conversion. It also improves internal link consistency,
code fence handling, and command-line behavior without introducing new
mandatory external dependencies.

## New Features

- Convert POD to Markdown using the new `--pod` command-line option or
  `Markdown::Render->pod_to_markdown()`. Input may be supplied as a file
  or through standard input on the command line.
- Use `Markdown::Render->normalize_anchor()` to generate consistent
  fragment identifiers across POD cross-references, generated tables
  of contents, backlinks, and generated HTML headings.
- Decode HTML entities using the bundled pure Perl `HTML::Entities::Lite`
  module, avoiding the additional dependencies of HTML::Parser.

POD conversion requires the optional `Pod::Markdown` module (3.400 or
later).

```shell
markdown-render --pod lib/My/Module.pm > README.md
markdown-render --pod --both lib/My/Module.pm > README.html
```

## Improvements and Bug Fixes

- Recognize language-qualified code fences, tilde fences, and fences of
  different lengths. Preserve directives and exclude example headings
  inside fenced blocks.
- Improve anchor normalization, including preservation of underscores
  and decoding of HTML entities. For example, `project.mk` now produces
  `#projectmk` rather than `#project-mk` when converting POD links.
- Improve HTML heading and GitHub permalink processing, preserving
  heading attributes, inline markup, and explicit heading IDs.
- Correct local fragment rewriting without modifying external URLs.
- Avoid rendering Markdown twice when using Text::Markdown::Discount.
- Correct explicit `--infile` handling, `--nocss` handling, default CSS
  propagation, and output file error diagnostics.
- Correct Git configuration discovery and username interpolation. Local
  Git configuration takes precedence over global configuration for each
  field.
- Avoid closing standard input or standard output unnecessarily.
- Correct the Net::SSLeay dependency name and remove redundant
  CLI::Simple submodule requirements.

## Compatibility Notes

Generated fragment identifiers may differ from earlier releases,
particularly for headings containing punctuation, underscores, or HTML
entities. Regenerate documentation and check any manually maintained
links to affected headings.

Duplicate headings are not automatically disambiguated. POD links to
list items may not have corresponding Markdown anchors.

The HTML and Markdown processing routines continue to target common
documentation patterns rather than implement complete parsers.

## Documentation and Development

- Rewrite the README and update library and command-line POD.
- Add regression tests for code fences, anchors, entity decoding, HTML
  postprocessing, and Git configuration.
- Add author tests for optional POD conversion and its command-line
  interface.
- Update the CPAN::Maker::Bootstrapper build infrastructure, including
  author dependency management and the LLM and PAUSE upload plugins.

## Installation

```shell
cpanm Markdown::Render
```

For POD conversion:

```shell
cpanm Pod::Markdown
```
