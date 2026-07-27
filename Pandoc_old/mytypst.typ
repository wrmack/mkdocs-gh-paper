//
// CogSci Proceedings Template
// Style file for the Annual Meeting of the Cognitive Science Society
//


/// Formats author and affiliation information according to CogSci conference style.
///
/// Authors appear on a single line in 11pt bold, centered, joined with commas
/// and ampersand. Optional superscript numbers link authors to affiliations.
/// Affiliations appear below in 10pt regular font.
///
/// Accepts multiple input patterns:
///
/// #example(```
/// // Named parameters with full dictionary structure
/// #format-authors(
///   authors: (
///     (name: [Author One], email: "a1@ua.edu", super: [1]),
///     (name: [Author Two], super: [2]),
///   ),
///   affiliations: (
///     (super: [1], affil: [Department A]),
///     (super: [2], affil: [Department B]),
///   ),
/// )
/// ```)
///
/// #example(```
/// // Positional arguments with tuple affiliations
/// #format-authors(
///   (
///     (name: [Author One], email: "a1@ua.edu", super: [1]),
///     (name: [Author Two], super: [2]),
///   ),
///   (
///     ([1], [Department A]),
///     ([2], [Department B]),
///   ),
/// )
/// ```)
///
/// #example(```
/// // Single shared affiliation (simplest form)
/// #format-authors(
///   (
///     (name: [Author One], email: "a1@ua.edu"),
///     (name: [Author Two]),
///   ),
///   [Department A],
/// )
/// ```)
///
/// Each author dictionary must contain:
/// - `name` (content): Author's full name (required)
/// - `email` (str): Email address (optional)
/// - `super` (content): Superscript linking to affiliation (optional)
///
/// Affiliations can be:
/// - Array of dictionaries: `((super: [1], affil: [Dept A]), ...)`
/// - Array of tuples: `(([1], [Dept A]), ...)`
/// - Single content: `[Shared Department]`
///
/// - authors (array): Array of author dictionaries, or first positional argument
/// - affiliations (array, content): Affiliation data, or second positional argument
/// -> content, none
#let format-authors(..args, authors: none, affiliations: none) = {
  // Internal: Normalizes heterogeneous author/affiliation input formats.
  //
  // Parameters:
  //   authors (array, none): Array of author dicts, or first positional arg
  //   affiliations (array, content, str, none): Affiliation data, or second positional arg
  //
  // Returns (dictionary):
  //   authors (array): ((name: content, email: str|none, super: content), ...)
  //   affiliations (array): ((super: content, affil: content), ...)
  let authors-structure-input(
    authors: none,
    affiliations: none,
    ..args,
  ) = {
    // Resolve authors and affiliations from either named or positional args
    let resolved-authors = if authors != none {
      authors
    } else if args.pos().len() >= 1 {
      args.pos().at(0)
    } else {
      ()
    }

    let resolved-affiliations = if affiliations != none {
      affiliations
    } else if args.pos().len() >= 2 {
      args.pos().at(1)
    } else {
      ()
    }

    // Validate resolved-authors is an array
    if resolved-authors != () {
      assert(
        type(resolved-authors) == array,
        message: "format-authors: 'authors' must be an array, got " + str(type(resolved-authors)),
      )
    }

    // Normalize affiliations to standard format
    let normalize-affiliations(affils) = {
      // Case: Empty/none
      if affils == none or affils == () {
        return ()
      }

      // Case: Single content value (one shared affiliation)
      if type(affils) == content {
        return ((super: [], affil: affils),)
      }

      // Case: Single string value
      if type(affils) == str {
        return ((super: [], affil: [#affils]),)
      }

      // Case: Array of affiliations
      if type(affils) == array {
        return affils
          .enumerate()
          .map(((idx, a)) => {
            // Already in dict format with affil key
            if type(a) == dictionary and "affil" in a {
              (
                super: a.at("super", default: []),
                affil: a.affil,
              )
            } // Tuple format: (super, affil)
            else if type(a) == array and a.len() >= 2 {
              (
                super: a.at(0),
                affil: a.at(1),
              )
            } // Single-element tuple: (affil,) - no super
            else if type(a) == array and a.len() == 1 {
              (super: [], affil: a.at(0))
            } // Single content in array (no super)
            else if type(a) == content {
              (super: [], affil: a)
            } // Single string in array
            else if type(a) == str {
              (super: [], affil: [#a])
            } else {
              assert(
                false,
                message: "format-authors: affiliation at index "
                  + str(idx)
                  + " has invalid type: "
                  + str(type(a))
                  + ". Expected dictionary with 'affil' key, array (super, affil), or content.",
              )
            }
          })
      }

      assert(
        false,
        message: "format-authors: 'affiliations' has invalid type: "
          + str(type(affils))
          + ". Expected array, content, or string.",
      )
    }

    // Normalize authors to standard format
    let normalize-authors(auths) = {
      if auths == () or auths == none {
        return ()
      }

      auths
        .enumerate()
        .map(((idx, a)) => {
          // Validate author entry is a dictionary
          assert(
            type(a) == dictionary,
            message: "format-authors: author at index " + str(idx) + " must be a dictionary, got " + str(type(a)),
          )
          assert(
            "name" in a,
            message: "format-authors: author at index " + str(idx) + " must have a 'name' key",
          )

          let name = a.name
          let email = a.at("email", default: none)

          // Normalize super: treat none and [] as equivalent (no superscript)
          let super-val = a.at("super", default: [])
          if super-val == none {
            super-val = []
          }

          (
            name: name,
            email: email,
            super: super-val,
          )
        })
    }

    // Process affiliations first
    let normalized-affiliations = normalize-affiliations(resolved-affiliations)

    // Process authors
    let normalized-authors = normalize-authors(resolved-authors)

    // Return standardized structure
    (
      authors: normalized-authors,
      affiliations: normalized-affiliations,
    )
  }

  // Use authors-structure-input to normalize all input formats
  let data = authors-structure-input(..args, authors: authors, affiliations: affiliations)
  let author-list = data.authors
  let affil-list = data.affiliations

  if author-list.len() == 0 {
    return none
  }

  // Helper to check if super is "empty" (none or empty content)
  let is-empty-super(s) = s == none or s == []

  // Build author entries: name + optional superscript + optional email
  // Use non-breaking spaces (~) within each entry to prevent line breaks.
  // This avoids box() which breaks text metrics with global top-edge/bottom-edge settings.
  let author-entries = author-list.map(entry => {
    let has-super = not is-empty-super(entry.super)
    let has-email = entry.email != none

    // Replace spaces in name with non-breaking spaces (U+00A0)
    // Handles both string names and simple content names like [Author Name]
    let name = if type(entry.name) == str {
      entry.name.replace(" ", "\u{00A0}")
    } else if "text" in entry.name.fields() {
      entry.name.fields().text.replace(" ", "\u{00A0}")
    } else {
      entry.name // Complex content: use as-is (may allow breaks)
    }

    if has-email {
      if has-super {
        [#name~(#entry.email)#super[#entry.super]]
      } else {
        [#name~(#entry.email)]
      }
    } else {
      if has-super {
        [#name#super[#entry.super]]
      } else {
        [#name]
      }
    }
  })

  // Join authors with comma/ampersand, binding & to second-to-last author
  // Pattern: "A", "A & B", "A, B & C", "A, B, C & D"
  // NOTE: Do NOT use box() here - it breaks text metrics when top-edge/bottom-edge
  // are set globally (causes ~2pt extra height). Use content concatenation instead.
  let authors-line = if author-entries.len() == 0 {
    []
  } else if author-entries.len() == 1 {
    author-entries.at(0)
  } else if author-entries.len() == 2 {
    // "A &" + " " + "B"
    author-entries.at(0) + [~& ] + author-entries.at(1)
  } else {
    // 3+ authors: "A," + " " + "B &" + " " + "C"
    let first-entries = author-entries.slice(0, -2).map(e => e + [, ])
    let second-to-last = author-entries.at(-2) + [~& ]
    let last = author-entries.last()
    first-entries.join([]) + second-to-last + last
  }

  // Build affiliation lines: superscript label + affiliation text
  let affil-lines = affil-list.map(entry => {
    let has-super = not is-empty-super(entry.super)
    if has-super {
      super[#entry.super~] + entry.affil
    } else {
      entry.affil
    }
  })

  // Produce a single content block with linebreaks, matching manual formatting structure
  if affil-lines.len() > 0 {
    return [
      #text(size: 11pt, weight: "bold", authors-line) \
      #(affil-lines.join(linebreak()))
    ]
  } else {
    return text(size: 11pt, weight: "bold", authors-line)
  }
}


/// Main CogSci conference template function.
///
/// This function applies the complete CogSci conference paper formatting to your document, including page layout, typography, and structural elements. It matches the official LaTeX template's visual output.
///
/// The template handles all standard conference requirements including title formatting (14pt bold, centered), author blocks, abstract (9pt), keywords, and proper page margins. Use with a show rule to apply the template to your entire document.
///
/// ```
/// #show: cogsci.with(
///   title: [Paper Title],
///   authors: format-authors(
///     (name: "Author One", email: "a1@ua.edu", affiliation: "Department Details")
///   ),
///   abstract: [This is the abstract text...],
///   keywords: ("keyword1", "keyword2"),
/// )
///
/// = Introduction
/// Paper content...
/// ```
///
/// ```
/// // Anonymous submission for review
/// #show: cogsci.with(
///   title: [Paper Title],
///   abstract: [Abstract text...],
///   keywords: ("cognitive science", "research"),
///   anonymize: true,
/// )
/// ```
///
/// - title (content, str, none): Paper title, displayed in 14pt bold and centered.
/// - authors (content, none): Pre-formatted author information from the `format-authors()` function. Ignored if `anonymize` is true.
/// - abstract (content, str, none): Paper abstract, displayed in 9pt font.
/// - keywords (array): Array of keyword strings to display after the abstract.
/// - anonymize (bool): If true, displays "Anonymous CogSci submission" instead of author information for blind review submissions.
/// - hyphenate (bool): If false, disables automatic hyphenation throughout the document.
/// - text-kwargs (dictionary): Additional named arguments to pass to `set text()`.
/// - page-kwargs (dictionary): Additional named arguments to pass to `set page()`.
/// - document-kwargs (dictionary): Additional named arguments to pass to `set document()`.
/// - body (content): The main document content.
///
/// -> content
#let cogsci(
  title: [],
  author-info: [],
  abstract: [],
  keywords: (),
  anonymize: false,
  hyphenate: true,
  text-kwargs: (:),
  page-kwargs: (:),
  document-kwargs: (:),
  mimic-latex: true, // WIP feature to better match LaTeX output // TODO: document
  body,
) = {
  // Runtime type validation for parameters

  assert(
    type(title) == content or type(title) == str or title == none,
    message: "cogsci: title must be content or string, got " + str(type(title)),
  )

  assert(
    type(author-info) == content or author-info == none,
    message: "cogsci: author-info must be content (e.g. the output of the format-authors() helper function), got "
      + str(type(author-info)),
  )

  assert(
    type(abstract) == content or type(abstract) == str or abstract == none,
    message: "cogsci: abstract must be content or string, got " + str(type(abstract)),
  )

  assert(
    type(keywords) == array,
    message: "cogsci: keywords must be an array, got " + str(type(keywords)),
  )

  assert(
    type(anonymize) == bool,
    message: "cogsci: anonymize must be a boolean, got " + str(type(anonymize)),
  )

  assert(
    type(hyphenate) == bool,
    message: "cogsci: hyphenate must be a boolean, got " + str(type(hyphenate)),
  )

  let x-target = sys.inputs.at("x-target", default: "pdf")

  // Set document metadata
  let doc-specs = (
    author: (),
    title: title,
    keywords: keywords,
    ..document-kwargs, // Additional user-specified document settings
  )
  if anonymize {
    doc-specs = doc-specs + (author: "Anonymous")
  }
  set document(..doc-specs) if x-target == "pdf"

  // Leading Calculation for TeX Gyre Termes
  //
  // Typst's `leading` parameter measures the space between the bottom edge of one line
  // and the top edge of the next line. This differs from traditional typography where
  // "leading" means baseline-to-baseline distance.
  //
  // With `top-edge: "cap-height"` and `bottom-edge: "descender"`:
  //   - Line height = cap-height + |descender|
  //   - baseline-to-baseline = leading + cap-height + |descender|
  //   - leading = baseline-to-baseline - (cap-height + |descender|) × font_size
  //
  // TeX Gyre Termes font metrics (from OS/2 table, 1000 units per em):
  //   - Cap Height: 662 (0.662 em)
  //   - Typo Descender: -217 (0.217 em absolute)
  //   - Theoretical ratio: 0.662 + 0.217 = 0.879 em
  //
  // However, empirical testing shows 0.8835 produces better LaTeX matching than 0.879.
  // Possible explanations:
  //   - Typst may apply internal padding/clearance beyond declared glyph bounds
  //   - Font hinting or rendering adjustments at specific sizes
  //   - LaTeX's own line spacing involves additional subtle factors
  //   - Interaction between Typst's text layout engine and font metrics
  //
  // The difference is small (0.0045 em = 0.045pt at 10pt) but accumulates over lines.
  //
  // Reference: https://github.com/typst/typst/issues/4224

  /// Calculate Typst leading parameter for desired baseline-to-baseline spacing.
  ///
  /// LaTeX uses `\@setfontsize\command{fontsize}{baselineskip}`, e.g. `\@setfontsize\normalsize{10}{12}`.
  /// This function uses the same parameter order for consistency.
  ///
  /// Formula: leading = baseline - line-height-ratio × font_size
  ///
  /// - font-size (length): Font size (first argument, matching LaTeX order).
  /// - baseline (length): Desired baseline-to-baseline distance (second argument).
  /// -> length
  let line-height-ratio = 0.8835 // empirically tuned (theoretical: 0.879 = cap-height + |descender|)
  let calc-leading(font-size, baseline) = {
    baseline - (line-height-ratio * font-size)
  }

  /* INDENTATION
  __Explicit__
  «Indent the first line of each paragraph by 1/8 inch (except for the first paragraph of a new section). Do not add extra vertical space between paragraphs.»

  __LaTeX__
  \parindent=0.125in
  */
  let indent = 1in / 8

  /* LINE HEIGHT
  __Explicit__
  «Use 10 point Times Roman with 12 point vertical spacing, unless otherwise specified.»

  __LaTeX__
  \renewcommand\normalsize{\@setfontsize\normalsize{10}{12}}
  */
  let line-height = 12pt

  /* PAGE LAYOUT
  __Explicit__
  «The text of the paper should be formatted in two columns with an overall width of 7 inches (17.8 cm) and length of 9.25 inches (23.5 cm), with 0.25 inches between the columns. Leave two line spaces between the last author affiliation and the text of the paper; the text of the paper (starting with the abstract) should begin no less than 2.75 inches below the top of the page. The left margin should be 0.75 inches and the top margin should be 1 inch. *The right and bottom margins will depend on whether you use U.S. letter or A4 paper, so you must be sure to measure the width of the printed text.* Use 10 point Times Roman with 12 point vertical spacing, unless otherwise specified.»

  __LaTeX__
  \setlength\oddsidemargin{-0.25in}
  \setlength\maxdepth{3pt}
  \setlength\textheight{9.25in}
  \addtolength\textheight{-\maxdepth}
  \setlength\textwidth{7in}
  \setlength\columnsep{0.25in}
  \setlength\topmargin{0in}
  \setlength\topskip{0.01pt}
  */
  let text-width = 7in // 17.8cm
  let text-height = 9.25in // 23.5cm
  let column-gap = 0.25in
  set page(
    paper: "us-letter", // 8.5" x 11"
    margin: (
      left: 0.75in, // fixed
      right: 0.75in, // based on paper size. For US Letter: 8.5" - 7" - 0.75" = 0.75"
      top: 1in, // fixed
      bottom: 0.75in, // based on paper size. For US Letter: 11" - 9.25" - 1" = 0.75"
    ),
    header: none,
    footer: none,
    numbering: none,
    columns: 2,
    ..page-kwargs, // Additional user-specified page settings
  ) if x-target == "pdf"
  set columns(gutter: column-gap)

  set text(
    /* Global settings */
    font: (
      "TeX Gyre Termes",
      "Times New Roman",
    ),
    top-edge: "cap-height",
    bottom-edge: "descender",
    lang: "en", // ISO 639-1/2/3 language code
    region: "US", // ISO 3166-1 alpha-2 region code
    /* Typography */
    kerning: true,
    ligatures: true,
    discretionary-ligatures: false,
    historical-ligatures: false,
    number-type: "lining",
    slashed-zero: false,
    overhang: false, // Default: true; allows punctuation to hang in the margin for more pleasing edge alignment in justified text. This looks better, but we're disabling it to respect the specified margins exactly.
    /* Body settings */
    size: 10pt,
    /* Draft settings */
    hyphenate: hyphenate,
    /* User overrides */
    ..text-kwargs, // Additional user-specified text settings
  )

  /* MATH FONT
  __LaTeX__ (cogsci_full_paper_template.tex line 45)
  \usepackage{newtxtext,newtxmath}

  newtxtext: Text font based on TeX Gyre Termes (Type 1 format for pdfLaTeX).
  newtxmath: Math font package providing Times-compatible math symbols.
    - Uses Type 1 fonts (.pfb) with TeX font metrics (.tfm) and virtual fonts (.vf)
    - Math italic derived from Times, with custom-tuned metrics
    - Symbols from txfonts with fixes and enhancements
    - Designed specifically for pdfLaTeX (not OpenType)

  __Typst__
  TeX Gyre Termes Math (v1.543): Native OpenType math font with MATH table.
    - Designed for Unicode engines (XeLaTeX/LuaLaTeX/Typst)
    - Basic serif script: TeX Gyre Termes (regular, bold, italic, bold italic)
    - Calligraphic, double-struck, Greek, Hebrew: drawn from scratch
    - Fraktur: from Leipziger Fraktur (Peter Wiegel)
    - Sans-serif: from TeX Gyre Heros
    - Monospaced: from TeX Gyre Cursor
    - Math extension programmed from scratch

  Note: newtxmath (Type 1) and TeX Gyre Termes Math (OpenType) are distinct fonts
  with different metrics and symbol coverage. Both are Times-compatible but not
  identical. Minor visual differences in math rendering may occur.

  New Computer Modern Math: Fallback if TeX Gyre Termes Math unavailable.
    - Typst's embedded default math font
    - Modern OpenType implementation of Computer Modern Math
  */
  show math.equation: set text(font: (
    "TeX Gyre Termes Math",
    "New Computer Modern Math",
  ))

  /* MATH EQUATION SETTINGS
  __LaTeX__
  \abovedisplayskip=7pt plus 2pt minus 5pt
  \belowdisplayskip=\abovedisplayskip
  \abovedisplayshortskip=0pt plus 3pt
  \belowdisplayshortskip=4pt plus 3pt minus 3pt
  Note: These are smaller than LaTeX defaults (12pt), appropriate for two-column format.

  __Typst__
  Typst doesn't distinguish between "short" and "long" display skips.
  Using the base value (7pt) for spacing.
  */

  // Display equation spacing (matches LaTeX \abovedisplayskip/\belowdisplayskip)
  // show math.equation.where(block: true): set block(
  //   above: 7pt, // LaTeX: 7pt plus 2pt minus 5pt
  //   below: 7pt, // LaTeX: same as above
  // )


  /* BODY
  __Explicit__
  «Indent the first line of each paragraph by 1/8 inch (except for the first paragraph of a new section). Do not add extra vertical space between paragraphs.»

  __LaTeX__
  \renewcommand\normalsize{\@setfontsize\normalsize{10}{12}}
  */
  set par(
    /* Global settings */
    justify: true,
    /* Body settings */
    first-line-indent: indent,
    leading: calc-leading(10pt, line-height), // calc-leading(font-size, baseline)
    spacing: calc-leading(10pt, line-height),
    /* Microtypography */
    linebreaks: "optimized",
    // justification-limits: (
    //   spacing: (min: 95%, max: 140%), // The spacing entry defines how much the width of spaces between words may be adjusted.
    //   tracking: (min: -0.005em, max: 0.015em), // The tracking entry defines how much the spacing between letters may be adjusted.
    // ),
  )

  /* LISTS
  __LaTeX__
  \topsep=4pt plus 1pt minus 2pt
  \partopsep=1pt plus 0.5pt minus 0.5pt
  \itemsep=1pt plus 1pt minus 0.5pt
  \parsep=1pt plus 1pt minus 0.5pt
  \leftmargin=10pt
  \labelsep=5pt
  */

  set list(
    tight: false,
    marker: ([•], [◦], [▪]), // Bullet styles
    indent: indent, // 1/8in matches LaTeX \leftmargin=10pt approximately
    body-indent: 0.5em,
    spacing: 1pt, // Matches LaTeX \itemsep=1pt
  )

  set enum(
    tight: false,
    indent: indent,
    body-indent: 0.5em,
    spacing: 1pt,
  )

  /* HEADINGS */

  // Disable heading numbering
  set heading(numbering: none)

  /* HEADINGS - Level 1
  __Explicit__
  «First level headings should be in 12 point, initial caps, bold and centered. Leave one line space above the heading and 1/4 line space below the heading.»

  __LaTeX__
  \def\section{\@startsection{section}{1}{\z@}%
    {-7pt plus -3pt minus -0pt}%    % beforeskip: 12pt above = 12 - (15 - 10) = 7pt
    {3pt plus 2pt minus 0pt}%       % afterskip:  3pt below  = 3 - (12 - 12) = 3pt
    {\Large\bfseries\centering}}
  \Large = 12pt font, 15pt baselineskip

  Note: LaTeX's @startsection calculates actual space as:
    beforeskip_actual = beforeskip + (heading_baselineskip - body_font_size)
    afterskip_actual = afterskip + (body_baselineskip - heading_font_size)
  */
  show heading.where(level: 1): it => {
    set block(
      above: line-height,
      below: if mimic-latex { 5.5pt } else { line-height / 4 },
    )
    set text(
      size: 12pt,
      weight: "bold",
    )
    align(center, it)
  }

  /* HEADINGS - Level 2
  __Explicit__
  «Second level headings should be 11 point, initial caps, bold, and flush left. Leave one line space above the heading and 1/4 line space below the heading.»

  __LaTeX__
  \def\subsection{\@startsection{subsection}{2}{\z@}%
    {-9pt plus -3pt minus -0pt}%    % beforeskip: 12pt above = 12 - (13 - 10) = 9pt
    {2pt plus 2pt minus 0pt}%       % afterskip:  3pt below  = 3 - (12 - 11) = 2pt
    {\large\bfseries\raggedright}}
  \large = 11pt font, 13pt baselineskip
  */
  show heading.where(level: 2): it => {
    set block(
      above: if mimic-latex { line-height + 0.3pt } else { line-height },
      below: if mimic-latex { 5.1pt } else { line-height / 4 },
    ) // explicitly, it should be `block(above: 11pt, below: 3pt)`
    set text(size: 11pt, weight: "bold")
    it
  }

  /* HEADINGS - Level 3
  __Explicit__
  «Third level headings should be 10 point, initial caps, bold, and flush left. Leave one line space above the heading, but no space after the heading.»

  __LaTeX__
  \def\subsubsection{\@startsection{subparagraph}{3}{\z@}%
    {-9pt plus -3pt minus -0pt}%    % beforeskip: 12pt above (empirically 9pt fits better)
    {-1em}%                         % afterskip: negative = run-in heading
    {\normalsize\bfseries}}
  \normalsize = 10pt font, 12pt baselineskip
  Negative afterskip means run-in heading (inline with following text)
  */

  show heading.where(level: 3): it => {
    v(line-height, weak: true)
    (
      block(above: 0pt, below: 0pt)
        + text(
          size: 10pt,
          weight: "bold",
          it.body + h(0.5em, weak: false),
        )
    )
  }

  /* FOOTNOTES
  __Explicit__
  «Indicate footnotes with a number in the text. Place the footnotes in 9 point font at the bottom of the column on which they appear. Precede the footnote block with a horizontal rule.»

  __LaTeX__
  \footnotesep=6.65pt
  \skip\footins=9pt plus 4pt minus 2pt
  \def\footnoterule{\kern-3pt \hrule width 5pc \kern 2.6pt}

  | Parameter       | Value                       | Description                                            |
  |-----------------|-----------------------------|--------------------------------------------------------|
  | \skip\footins   | 9pt                         | Space between body text baseline and footnote rule     |
  | \footnotesep    | 6.65pt                      | Height of strut before first footnote (vertical space) |
  | \footnoterule   | \kern-3pt \hrule \kern2.6pt | Rule + kerns (5pc = 60pt wide rule)                    |
  | \footnotesize   | 9pt font, 10pt baseline     |                                                        |

  With \maxdepth=3pt and footnote descenders ~2.7pt, footnotes positioning is affected.
  */
  set footnote(numbering: "1")

  let footnote-separator-line = line(length: 60pt, stroke: 0.5pt)
  set footnote.entry(
    separator: if mimic-latex {
      footnote-separator-line
      v(1.7pt) // raise separator by adding extra padding below it
    } else {
      footnote-separator-line
    },
    gap: if mimic-latex { 2.8pt } else { 0.5em },
    indent: if mimic-latex { 12.7pt } else { indent },
    clearance: if mimic-latex { 9pt } else { 1em },
  )

  show footnote.entry: it => {
    set text(
      size: 9pt,
      top-edge: "cap-height",
      bottom-edge: "descender", // must match main text to include descenders in layout bounds
    )
    set par(
      first-line-indent: indent,
      hanging-indent: 0pt,
      leading: calc-leading(9pt, 10pt), // \footnotesize: 9pt font, 10pt baseline
      spacing: calc-leading(9pt, 10pt),
    )
    it
  }


  /* FIGURES
  __Explicit__
  «Number figures sequentially, placing the figure number and caption, in 10 point, after the figure with one line space above the caption and one line space below it»

  __LaTeX__
  \abovecaptionskip default is only 10pt, not 12pt
  */
  set figure(numbering: "1")
  show figure.caption: it => {
    set par(first-line-indent: 0pt)
    it
  }
  show figure: set block(
    above: if mimic-latex { 11pt } else { line-height },
    below: if mimic-latex { 17pt } else { line-height },
  )
  show figure: set figure(gap: if mimic-latex { 17.5pt } else { line-height })

  /* TABLES
  __Explicit__
  «Number tables consecutively. Place the table number and title (in 10 point) above the table with one line space above the caption and one line space below it»
  */
  show figure.where(kind: table): set block(
    above: if mimic-latex { 21pt } else { line-height },
    below: if mimic-latex { 22.5pt } else { line-height },
  )
  show figure.where(kind: table): set figure(gap: if mimic-latex { 10pt } else { line-height })
  show figure.where(kind: table): set figure.caption(position: top)

  // Table styling to match LaTeX tabular
  // LaTeX aligns text baseline so ascenders are near the top of cells
  // Typst centers text vertically, so we use asymmetric inset to match LaTeX
  set table.hline(stroke: 0.4pt)
  set table.vline(stroke: 0.4pt)

  show table: set text(
    top-edge: "cap-height", /// "cap-height" is correct, don't change to "ascender"
    bottom-edge: "descender",
  )
  show table: set table(
    stroke: none,
    gutter: 0em,
    // align: left, // LaTeX default, but intentionally leaving out here
    inset: (top: 2pt, bottom: 1.3pt, x: indent),
    /* Debugging */
    // stroke: 1pt,
    // gutter: 1em,
    // inset: 1.1em,
  )

  /* TITLEBOX
  __Explicit__
  «Leave two line spaces between the last author affiliation and the text of the paper; the text of the paper (starting with the abstract) should begin no less than 2.75 inches below the top of the page.»

  __LaTeX__
  \setlength\titlebox{1.75in}       % Minimum height from top margin to body
  \def\@maketitle{%
    ...
    {\LARGE\bfseries \@title \par}  % Title: 14pt font, 17pt baseline
    \vskip 1em                      % Gap after title
    \cogsci@showauthor              % Authors
    \vskip 24pt\relax               % 24pt buffer before body text
  }

  Titlebox grows to fit content; always maintains 24pt buffer before body.
  Body text starts at least 2.75in from top of page (1in margin + 1.75in titlebox).
  */
  /* TITLEBOX STRUCTURE
  LaTeX uses one \centering for the entire titlebox:
    \setbox\@tempboxa=\vbox{%
      \centering              % One centering context for all content
      {\LARGE\bfseries \@title \par}%
      \vskip 1em%
      \cogsci@showauthor      % Inherits centering
      \vskip 24pt\relax       % Buffer before body text (INSIDE measured box)
    }%
    \ifdim\ht\@tempboxa<\titlebox
      \vbox to\titlebox{\unvbox\@tempboxa\vfill}%  % Pad to min height
    \else
      \box\@tempboxa          % Use as-is if content exceeds min height
    \fi
  */
  let titlebox-content = align(center)[
    // TITLE
    // LaTeX: {\LARGE\bfseries \@title \par} - 14pt font, 17pt baselineskip
    #if title != none {
      set par(
        leading: calc-leading(14pt, 17pt),
        spacing: calc-leading(14pt, 17pt),
        justify: true,
      )
      block(text(
        title,
        size: 14pt,
        weight: "bold",
        top-edge: "cap-height",
        bottom-edge: "descender",
      ))
    }

    // LaTeX: \vskip 1em (10pt at \normalsize)
    // Empirically 12.7pt needed to match LaTeX visually due to spacing model differences
    #v(if mimic-latex { 12.7pt } else { 12pt }, weak: true)

    // AUTHOR BLOCK
    // LaTeX: \cogsci@showauthor - inherits \centering from titlebox
    #block[
      #set par(justify: false)
      #if anonymize {
        format-authors(((name: [Anonymous CogSci submission]),))
      } else {
        author-info
      }
    ]
  ]

  // measure() defaults to infinite width, which produces incorrect height for wrapped text. Thus, actual text width (7in) must be provided.
  context {
    let min-height = 2.75in - 1in // Minimum titlebox height (body starts at 2.75in from page top)
    let buffer = if mimic-latex { 24pt - 2pt } else { line-height * 2 } // LaTeX: \vskip 24pt\relax

    // Measure with text width constraint (__Explicit__: «The text of the paper should be formatted in two columns with an overall width of 7 inches ...»)
    let content-height = measure(width: 7in, titlebox-content).height

    // clearance handles BOTH the min-height padding AND the 24pt buffer:
    // - If content is small: clearance = min-height - content (ensures body at 2.75in)
    // - If content is large: clearance = buffer (ensures at least 24pt gap)
    let gap-needed = calc.max(buffer, min-height - content-height)

    place(
      top + center,
      scope: "parent",
      float: true,
      clearance: gap-needed,
      block(
        width: 100%,
        height: auto,
        breakable: false,
        clip: false,
        titlebox-content,
      ),
    )
  }

  set align(top)

  /// Formats the keywords section following CogSci style.
  ///
  /// Displays keywords in 9pt font with bold "Keywords:" label, separated by semicolons.
  ///
  /// - keywords-array (array): Array of keyword strings.
  ///
  /// -> content
  let format-keywords(keywords-array) = {
    // Runtime type validation
    assert(
      type(keywords-array) == array,
      message: "format-keywords: keywords-array must be an array, got " + str(type(keywords-array)),
    )

    text(size: 9pt)[
      #text(weight: "bold")[Keywords:]
      #keywords-array.join("; ")
    ]
  }


  /* ABSTRACT
  __Explicit__
  «The abstract should be one paragraph, no more than 150 words, indented 1/8 inch on both sides, in 9 point font with single spacing.»

  __Word__
  9pt font with exact 10pt line spacing

  __LaTeX__
  \renewenvironment{abstract}{
    \centerline{\normalsize\bfseries Abstract}
    \vskip 1em
    \begin{list}{}{%
      \setlength{\leftmargin}{0.125in}%
      \setlength{\rightmargin}{0.125in}%
      \setlength{\topsep}{0pt}%
      \setlength{\parsep}{10pt}%
    }\item\relax
    \small
  }{\par\end{list}}

  \small = 9pt font, 10pt baselineskip
  */
  block(above: 0pt, below: 0pt, inset: 0pt, outset: 0pt)[
    #pad(x: indent, top: 1pt, bottom: 2pt)[
      #set text(size: 9pt)  // LaTeX \small
      #set par(
        first-line-indent: indent,
        justify: true,
        leading: calc-leading(9pt, 10pt), // \small: 9pt font, 10pt baseline
        spacing: calc-leading(9pt, 10pt),
      )

      /*
      __Explicit__
      «The heading "Abstract" should be 10 point, bold, centered, with one line of space below it. This one-paragraph abstract section is required only for standard proceedings papers. Following the abstract should be a blank line, followed by the header "Keywords:" and a list of descriptive keywords separated by semicolons, all in 9 point font...»

      __Word__
      10pt bold centered heading "Abstract" with 6pt space below

      __LaTeX__
      \centerline{\normalsize\bfseries Abstract}
      \vskip 1em
      */
      #if abstract != none {
        block(width: 100%, above: 0pt, below: line-height)[
          #if mimic-latex { v(-1pt, weak: false) }
          #align(center, heading(
            outlined: false,
            numbering: none,
            text(
              "Abstract",
              size: 10pt,
              weight: "bold",
              top-edge: "cap-height",
              bottom-edge: "descender",
            ),
          ))
        ]
        abstract
      }

      #if keywords != none and keywords.len() > 0 {
        block(above: 12pt, format-keywords(keywords)) // should be 9 but LaTeX uses less
      }
    ]
  ]

  /* BIBLIOGRAPHY
  __Explicit__
  «Use a first level section heading, "References", as shown below. Use a hanging indent style, with the first line of the reference flush against the left margin and subsequent lines indented by 1/8 inch.»

  __Typst__
  Extremely hacky solution since `#show bibliography: set par(...)` no longer works in the latest Typst versions.
  */
  show bibliography: bib-it => {
    show block: block-it => context {
      if block-it.body == auto {
        block-it
      } else {
        if block-it.body.func() != [].func() {
          // block-it.body
          // parbreak()
          block-it
        } else {
          // par(block-it.body)
          // block-it.body
          set par(
            first-line-indent: 0pt,
            hanging-indent: -6pt,
          )
          pad(left: 15pt)[
            #par(block-it.body)]
        }
      }
    }
    bib-it
  }

  set bibliography(title: "References", style: "apa")

  /* APA MODIFICATIONS
  __Explicit__
  «Follow the APA Publication Manual for citation format, both within the text and in the reference list, with the following exception: use the same format for unpublished references as for published ones. Alphabetize references by the surnames of the authors, with single author entries preceding multiple author entries. Order references by the same authors by the year of publication, with the earliest first. Include DOIs if available.»
  */

  body
}


#let anonymize = false // Set to false for the final submission

#let hyphenate = false // Set to false to disable hyphenation (useful for proofreading)

#show: cogsci.with(
  title: [How to Make a Proceedings Paper Submission],
  author-info: format-authors(
    authors: (
      (
        name: [Author N. One],
        email: "a1@uni.edu",
        super: [1],
      ),
      (
        name: [Author Number Two],
        super: [2],
      ),
    ),
    affiliations: (
      (super: [1], affil: [Department of Hypothetical Sciences, University of Illustrations]),
      (super: [2], affil: [Department of Example Studies, University of Demonstrations]),
    ),
  ),
  abstract: [
    Include no author information in the initial submission, to facilitate blind review. AI tools cannot be listed as authors, and authors retain full responsibility for the accuracy, integrity, and originality of all content in their manuscripts. This includes verifying factual claims, ensuring proper attribution of ideas, and confirming that the work meets standards for academic integrity and does not contain plagiarized content. See the Acknowledgments section of the template for AI use declaration and acknowledgment. The abstract should be one paragraph, no more than 150~words, indented 1/8~inch on both sides, in 9~point font with single spacing. The heading "*Abstract*" should be 10~point, bold, centered, with one line of space below it. This one-paragraph abstract section is required only for standard proceedings papers. Following the abstract should be a blank line, followed by the header "*Keywords:*" and a list of descriptive keywords separated by semicolons, all in 9~point font, as shown below.
  ],
  keywords: (
    "add your choice of indexing terms or keywords",
    "kindly use a semicolon",
    "between each term",
  ),
  anonymize: anonymize,
  hyphenate: hyphenate,
)


= Voting - historical background
<voting---historical-background>
A community needs to make decisions that affect the community as a
whole. A community that comprises a full nation state or even a more
local community of any size cannot make these decisions as a plenary.
Instead, the community identifies those who will make these decisions on
behalf of the community. Those identified to make decisions that affect
the whole community convene to discuss the issues at hand and make
decisions.

Decisions are made by voting. The decision on who should represent the
community in order to make decisions on behalf of the community is
carried out by way of holding an election in which the community cast
votes. Once elected, representatives also use voting to make decisions
about the issues affecting the community.

An alternative framing of the rationale for electing representatives
consists in the statement that there should be no taxation without
representation. In this framing, it is important that tax-payers (or
rate-payers at the local level) are represented in decision-making.

https:/\/en.wikipedia.org/wiki/History\_of\_voting\_in\_New\_Zealand \
https:/\/www3.parliament.nz/en/visit-and-learn/how-parliament-works/fact-sheets/participation
\
https:/\/web.archive.org/web/20111109015352/http:/\/www.elections.org.nz/elections/key-dates-electoral-reform.html
\
#link("https://www.nzlii.org/nz/legis/hist_act/mca18447v1844n12381/")[Municipal Corporations Act 1844]
\
#link("https://ndhadeliver.natlib.govt.nz/webarchive/20260518025251/http://nzetc.victoria.ac.nz/tm/scholarly/tei-GovCons-t1-body-d1-d1.html")[Constitution Act 1852 - a UK Act],
#link("https://www.nzlii.org/nz/other/NZConLRes/1852/1.html")[also] \
#link("https://ndhadeliver.natlib.govt.nz/webarchive/20211206100152/http://nzetc.victoria.ac.nz/tm/scholarly/name-460076.html")[Methods of Election, 1882]
\
#link("https://ndhadeliver.natlib.govt.nz/webarchive/20240118224117/https://electoralreview.govt.nz/publications/")[Electoral Review]
\
#link("https://www.nzlii.org/nz/legis/hist_act/ea189357v1893n18180/")[Electoral Act 1893]
#link("https://elections.nz/assets/Report-of-the-Royal-Commission-on-the-Electoral-System-1986/appendix-a.pdf")[Electoral Law of NZ, a brief history]
\- Royal Commmission \
#link("https://www.nzlii.org/nz/other/NZRoyalC/1986/2.html")[Alterative Royal Commission pdf]

= History of voting in New Zealand
<history-of-voting-in-new-zealand>
== Municipal Corporations Act 1844
<municipal-corporations-act-1844>
Prior to the New Zeland Constitution Act 1852, legislation was enacted
by the Governor, with the advice and consent of the Legislative Council.
One such Act was the Municipal Corporations Act 1844#footnote[The
#link("https://www.nzlii.org/nz/legis/hist_act/mca18447v1844n12381/")[Municipal Corporations Act 1844].].
It provided for every settlement having a population of 2,000 to be a
borough and to have a council comprising a mayor and aldermen, elected
by burgesses. The provision for providing councils was for the "good
order, health and convenience of inhabitants".

The election process is described in that Act as follows:

#quote(block: true)[
#block[
#set enum(numbering: "1.", start: 14)
+ On the first Monday of the month next but one succeeding the time
  appointed for the making out of the first Burgess Roll, the burgesses
  of the borough shall proceed to elect eighteen persons, being
  burgesses.

+ The Returning Officer shall arrange the names of the eighteen persons
  so elected on a list according to the number of votes given for each,
  so that the name of every person who shall have received a higher
  number of votes shall be placed before the name of every person who
  shall have received a lower number of votes.

+ The twelve burgesses whose names shall stand highest upon the list
  shall be declared by the Returning Officer to be Aldermen of the
  borough.

+ The Mayor of the borough shall be one of the Aldermen thereof, to be
  determined in manner hereinafter provided.

+ The names of the six remaining burgesses shall form a "reserved list,"
  out of which all extraordinary vacancies in the Council until the next
  general election thereof shall be supplied in the order ofpriority on
  the list.

+ The election of the eighteen persons before mentioned shall be
  conducted in the manner following :-Every burgess may vote for any
  number of persons not exceeding the number then to be chosen, by
  delivering to the Returning Officer a voting paper containing the
  Christian names and surnames of the persons for whom he votes, with
  their respective places of abode and description, such paper being
  signed with the name of the burgess so voting, and setting forth his
  place of abode and description.

+ The voting shall commence at nine of the clock in the forenoon, and
  shall finally close at four of the clock in the afternoon of the same
  day.

+ No inquiry shall be permitted at any election as to the right of any
  person to vote except only as follows, that is to say,-That the
  Returning Officer shall, if required by any two burgesses, put to any
  voter at the time of his delivering in of his voting paper, and not
  afterwards, the following questions or either of them, and no others
  :-

  Are you the person whose name is signed as "A.B." to the voting paper
  now delivered in by you?

  Are you the person whose name appears as "A.B." on the Burgess Roll
  now in force for this borough?

  And no person required to answer either of the said questions shall be
  permitted to vote until he shall have answered the same.

+ If any person shall wilfully make a false answer to either of the
  questions aforesaid, he shall be guilty of a misdemeanour.

+ At the close of the election the Returning Officer shall ascertain the
  number of votes given for every person whose name shall appear upon
  \.the voting papers, and so many of such persons, being equal to the
  number of persons then to be chosen, as shall have the greatest number
  of votes shall be deemed to be elected.

+ The Returning Officer shall then make out a list of the names of the
  persons so elected, arranging them as hereinbefore required, and shall
  forthwith publish the same.
]
]

== New Zealand Constitution Act 1852
<new-zealand-constitution-act-1852>
The New Zealand Constitution Act 1852#footnote[The New Zealand
Constitution Act \[1852\]: Together With Correspondence Between The
Secretary Of State For The Colonies And The Governor-In-Chief Of New
Zealand In Explanation Thereof -
#link("https://ndhadeliver.natlib.govt.nz/webarchive/20211215075924/http://nzetc.victoria.ac.nz/tm/scholarly/tei-GovCons-t1-body-d1-d1.html")[The New Zealand Constitution Act 1852]]
was enacted in the United Kingdom. This Act established, among other
things, New Zealand's House of Representatives, Provincial Councils and
their Superintendents and made provision for Municipal Corporations.

The details of elections were made by proclamation#footnote[The New
Zealand Constitution Act \[1852\]: Together With Correspondence Between
The Secretary Of State For The Colonies And The Governor-In-Chief Of New
Zealand In Explanation Thereof -
#link("https://ndhadeliver.natlib.govt.nz/webarchive/20260601202046/http://nzetc.victoria.ac.nz/tm/scholarly/tei-GovCons.html")[Despatches and Proclamations]].
Of relevance to methods of voting, the proclamation setting out the
election of "Superintendents of Provinces, of the Members of the House
of Representatives, Elections, and of the Members of the Provincial
Councils," included the following provisions#footnote[The New Zealand
Constitution Act \[1852\]: Together With Correspondence Between The
Secretary Of State For The Colonies And The Governor-In-Chief Of New
Zealand In Explanation Thereof -
#link("https://ndhadeliver.natlib.govt.nz/webarchive/20260601203304/http://nzetc.victoria.ac.nz/tm/scholarly/tei-GovCons-t1-body-d7-d1-d11.html")[Proclamation: Sec III - General Regulation].
This Proclamation was also referred to in the advice paper to the
#link("https://elections.nz/democracy-in-nz/what-is-new-zealands-system-of-government/report-of-the-royal-commission-on-the-electoral-system")[1986 Royal Commission on the Electoral System]:
#link("https://elections.nz/assets/Report-of-the-Royal-Commission-on-the-Electoral-System-1986/appendix-a.pdf")[Electoral Law of NZ, a brief history]]:

#quote(block: true)[
#block[
#set enum(numbering: "1.", start: 41)
+ On the day of Nomination so to be fixed as aforesaid, the Returning
  Officer shall preside at a meeting to be holden at noon, at the chief
  Polling Place for the District, and shall declare the purpose for
  which such meeting is held: And if at such meeting there be no more
  candidates proposed than the number of Members to be returned, the
  Returning Officer shall declare such Candidate or Candidates to be
  duly elected, and shall make his return accordingly.

+ In the event of there being more Candidates than the number to be
  elected, the Returning Officer shall call for a show of hands
  separately in favour of each Candidate, and after such shew of hands,
  shall declare the person or persons on whom the Election has fallen,
  and shall return the same accordingly, unless a Poll be demanded by
  some one of the Candidates, or by not less than six Electors on his
  behalf.

+ On such demand as aforesaid being made for a Poll, the Polling shall
  be taken on the day so to be fixed as aforesaid, the voting to
  commence at any time after nine o'clock of the said day, and to close
  at four o'clock in the afternoon of the same day.

+ The Polling shall take place before the Returning Officer or his
  Deputy, and the voting shall be conducted in the manner following,
  that is to say,---

+ Every Elector for the District may vote for any number of persons not
  exceeding the number of persons then to be chosen, by delivering to
  the Returning Officer or his Deputy a Voting Paper containing the
  Christian names and Surnames of the persons for whom he votes,
  together with their place of abode and description, and signed with
  the name of the Elector so voting, and setting forth his own place of
  abode and description.

+ No enquiry shall be permitted at any such Election as to the right of
  any person to vote except only as follows: that is to say, the
  Returning Officer or his deputy shall, if required by any two Electors
  for the District, put to any voter at the time of his delivering in of
  his Voting Paper, and not afterwards, the following questions, and no
  others:---

  Are you the person whose name is signed as (A.B.) to the Voting Paper
  now delivered in by you ?

  Are you the person whose name appears as (A.B.) on the Electoral Roll
  now in force for the District of ( ) ?

  Have you already voted at the present Election ?

  And no person required to answer any of the said questions shall be
  permitted or qualified to vote until he shall have answered the same,
  the first two affirmatively, and the last negatively.

+ As soon as conveniently may be after the Election of Members of the
  House of Representatives, and of Members of the Provincial Council,
  shall have been held, the Returning Officer for the District shall, at
  the place of nomination, openly declare the state of the Poll, and
  shall at the same time declare the name or names of the person or
  persons who may have been duly elected at such election. And in the
  event of the number of votes being found to have been equal for any
  two or more Candidates, he shall by his casting vote declare which of
  the said Candidates shall be elected: Provided that no Returning
  Officer shall vote at any Election of which he is the Returning
  Officer, except in the case of an equality of votes as aforesaid.

+ The name or names of the person or persons so elected as Member of a
  Provincial Council, or as Member of the House of Representatives,
  shall be inserted in or endorsed upon the Writ by the Returning
  Officer; and such Writ shall be returned by him to the Governor or to
  the Superintendent, in the case of an Election to supply a vacancy in
  the Provincial Council within the time by which such Writ may be
  returnable.
]
]

== Bribery
<bribery>
During the Parliamentary session commencing 1854 a Select Committee was
appointed to "consider the expendiency of bringing in a Bill for the
prevention of Bribery at Elections". The committee unanimously
recommended that a "Bribery Act" was essential#footnote[Parliamentary
Papers, Votes and Proceedings of the House of Representatives, 1854
Session,
#link("https://paperspast.natlib.govt.nz/parliamentary/VP1854-I-II.2.1.39")[Report].
The Auckland Provincial Council enacted a
#link("https://www.nzlii.org/nz/legis/auk_ord/bato1855248/bato1855248.html")["Bribery and Treating Ordinance 1855"].
(TODO - quote it??)]. Bribery was addressed in the "Corrupt Practices
Prevention Act 1858 - AN ACT to make provision for the Prevention of
Corrupt Practices at
Elections"#footnote[#link("https://www.nzlii.org/nz/legis/hist_act/cppa185821a22v1858n57474/cppa185821a22v1858n57474.html")[Corrupt Practices Prevention Act 1858]].
The Act defined "bribery", "treating" and "undue influence". It also
disallowed the giving of refreshments on polling day, the giving of any
"Cockade, Ribbon, or other mark of distinction" the displaying of any
flag, banner or party emblem.

The Corrupt Practices Prevention Act
1881#footnote[#link("https://www.nzlii.org/nz/legis/hist_act/cppa188145v1881n13415/")[Corrupt Practices Prevention Act 1881]]
repealed and replaced the 1858 Act. This Act is very comprehensive and
addresses: - bribery - treating - undue influence - other practices
deemed illegal - personation.

Consequences included imprisonment, fines, disqualification from voting
and an affected candidate having to stand down (even if elected).

== Regulation of Elections Act 1858
<regulation-of-elections-act-1858>
The Regulation of Elections Act
1858#footnote[#link("https://www.nzlii.org/nz/legis/hist_act/roea185821a22v1858n56381/")[Regulation of Elections Act 1858].]
was "An Act to make provision for the Regulation and Conduct of
Elections of Members of the House of Representatives".

#quote(block: true)[
#block[
#set enum(numbering: "I.", start: 6)
+ On the day of nomination so to be fixed as aforesaid the Returning
  Officer shall preside at a meeting to be held at noon at the Principal
  Polling Place of the District, and shall declare the purpose for which
  the meeting is held.

+ Every Candidate shall be proposed by an Elector duly qualified to vote
  at the Election and seconded by another Elector so qualified, and if
  there be no more Candidates proposed and seconded than the number of
  members to be returned, the Returning Officer shall declare such
  Candidate or Candidates to be duly elected and shall make a return
  accordingly.

+ In the event of there being more Candidates proposed and seconded than
  the number to be elected, the Returning Officer shall call for a show
  of hands separately in favour of each Candidate, and after such show
  shall declare the persons in whose favour the show of hands shall
  appear to have been \; and if thereupon a Poll be not demanded by one
  of the Candidates or by not less than two electors, the Returning
  Officer shall declare such persons to be duly elected.

+ The names of the persons so declared to be elected shall be endorsed
  on the Writ by the Returning Officer as the persons duly elected in
  pursuance thereof, and the Writ shall be returned by him to the
  Govenor forthwith.

+ It shall be lawful for any Candidate, so nominated as aforesaid at any
  time thereafter to withdraw his name as a Candidate by giving a notice
  in the form numbered 3 in the said Schedule, or to the like effect,
  signed by the said Candidate in the presence of, and attested by a
  Justice of the Peace; and whenever any Candidate shall so withdraw,
  the Returning Officer shall forthwith publish such notice in such
  manner as he shall deem best calculated for giving full publicity to
  the same, and if after such withdrawal there shall be no more
  Candidates than persons to be elected, no Poll shall be taken, but the
  Returning Officer shall declare at the foot of such last mentioned
  notice in the form numbered 4 in the said Schedule, or to the like
  effect that such Candidates are duly elected, and shall endorse the
  Writ accordingly, and return the same to the Governor within the time
  by which the same shall have been made returnable.

+ If a Poll be demanded as aforesaid the Returning Officer shall then
  declare the day on which the same shall be taken being the day so to
  be fixed as aforesaid, and on that day at every Polling place of which
  notice shall have been given as aforesaid, and at no other the Poll
  shall be opened at 9 o'clock in the morning, and shall finally close
  at 4 o'clock in the afternoon of the same day, unless adjourned as
  hereinafter provided by reason of riot or other interruption.
]
]

== Personation
<personation>
#quote(block: true)[
#block[
#set enum(numbering: "I.", start: 20)
+ If at any Election any person shall knowingly personate and falsely
  assume to vote in the name of any other person whose name appears on
  the Electoral Roll then in force, whether such other person be then
  living or dead, or if the name of the said other person be the name of
  a ficticious person, every such person shall be guilty of a
  Misdemeallour, and on being convicted thereof, shall be punished by
  imprisonment for a term not exceeding two years, together with hard
  labour.
]
]

== Bribery
<bribery-1>
#quote(block: true)[
#block[
#set enum(numbering: "I.", start: 17)
+ The Returning Officer or Deputy Returning Officer shall also, if he
  think fit, or if required as aforesaid, administer an Oath in the form
  numbered 6, in the said Schedule to any Elector before he shall have
  affixed his signature as aforesaid, and not afterwards, and such
  Returning Officer or his Deputy shall likewise, if he think fit, or if
  required as aforesaid, administer an Oath against Bribery, in the Form
  numbered 7 in the said Schedule.
]

…

FORM NO.6.

I do swear that I am the person whose name appears as (here specify
name) on the Electoral Roll now in force for the Electoral District of
(here specify name) and that I have not already voted either at this
Polling-place or elsewhere, at this present election---So help me God.

FORM NO.7.

I, A. B, do swear that I have not received or had by myself or any
person whomsoever in trust for me, or for my use or benefit, or for the
use or benefit of any member of my family or kindred, or any friend or
dependent, directly or indirectly, any sum or sums of money, office,
employment, gift, or reward, or any promise, or security for any money,
office, place of emolument, gift or reward, by way of consideration,
expressed or implied, for giving my vote at this election - So help me
God.
]

== Summary
<summary>
