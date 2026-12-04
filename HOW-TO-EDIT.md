# How to edit and extend the book

Everything is written in `.qmd` files: ordinary Markdown with a few marks for the activities.

## 1. Edit in the browser (quickest)

1. On any page of the book, click **Edit this page** (right-hand column, at the bottom).
2. GitHub opens the chapter. Click the pencil, make your changes and press **Commit changes**.
3. The website updates itself in about 30 minutes (the "Publicar libros" task in the website repository does this). In a hurry? Website repository → *Actions* → *Publicar libros* → *Run workflow*.
4. The *Actions* tab of this repository runs automatic checks (activities, accessibility, questions). If it turns red, open the log: it names the chapter and the line.

## 2. Where things are

| I want to change… | File |
|---|---|
| The text of a chapter | `NN-name.qmd` |
| The order of chapters, or add one | `_quarto.yml`, under `chapters:` |
| The glossary | `92-glosario.qmd` |
| The bibliography | `referencias.bib` (cite with `@key` or `[@key]`) |
| Colours and fonts | `estilos.scss` and `estilos-oscuro.scss` |

## 3. Activities (copy, paste and adapt)

Every activity needs a unique id starting with `#ia-`.

```markdown
::: {.ordenar #ia-e1-order titulo="Put the steps in order"}
1. First step
2. Second step
:::

::: {.clasificar #ia-e1-sort titulo="Hedge or booster?" categorias="Hedge|Booster"}
- "may suggest" → Hedge
- "clearly demonstrates" → Booster // Optional explanation after //.
:::

::: {.webex-check .webex-box}
1. Question {{< mcq "wrong" "*right" "wrong" >}}
2. Type the word: {{< fitb "answer" >}}
:::
```

Scenarios (`.escenario`) and image hotspots (`.zonas`) follow the examples you will find in the chapters: copy one and change the text.

## 4. Releasing a version with a DOI

When you have accumulated important changes, update `version:` in `CITATION.cff` and create a GitHub *release* (`vX.Y.Z`). Zenodo assigns a version DOI; the general DOI of the book does not change.
