# Public Source Catalog

As of April 7, 2026, the skill can treat these public or public-plus-key sources as its network corpus when the user has no private dataset.

## Built-In Public Aggregation

`fetch-quote-context.ps1` now prefers a multi-source network stack instead of a single public API.

Auto aggregation order:

1. configured custom endpoint, if present
2. QuoteGarden
3. Quotable
4. Wikiquote via the MediaWiki Action API
5. ZenQuotes, if an API key is configured
6. API Ninjas Quotes, if an API key is configured
7. local seed corpus as fallback

`fetch-dialogue-context.ps1` now prefers:

1. configured custom dialogue endpoint, if present
2. Hugging Face datasets-server search
3. Wikiquote via the MediaWiki Action API
4. local dialogue seed corpus as fallback

## Rewrite Sources

## 1. QuoteGarden

Links:

- https://quote-garden.onrender.com/api/v3/quotes
- https://github.com/pprathameshmore/QuoteGarden

Why use it:

- free public quote API
- supports topical query search without authentication
- useful as the first broad pass for betrayal, confidence, apology, ego, and status themes

Best for:

- rewrite mode
- short thematic inspiration
- quickly gathering multiple quote textures from a plain-English query

## 2. Quotable

Links:

- https://api.quotable.io
- https://github.com/lukePeavey/quotable

Why use it:

- open-source quote API
- exposes quote search plus tags and author metadata
- good second-pass enrichment when QuoteGarden is too thin or too generic

Best for:

- rewrite mode
- clean topical search
- adding more stylistic density to `auto` mode

## 3. Wikiquote via MediaWiki

Links:

- https://en.wikiquote.org/wiki/Main_Page
- https://www.mediawiki.org/wiki/API:Search
- https://www.mediawiki.org/wiki/Extension:TextExtracts

Why use it:

- broad quote compendium with strong character and franchise coverage
- searchable through the official MediaWiki Action API
- useful for posture, social framing, and scene energy

Best for:

- character-adjacent style texture
- fiction, celebrity, or theme pages
- situations where the user wants polished attitude rather than raw insult

Important:

- use page snippets and extracts as inspiration only
- never lift recognizable lines into final output

## 4. ZenQuotes

Links:

- https://zenquotes.io/
- https://docs.zenquotes.io/zenquotes-documentation/

Why use it:

- public quote service with keyword-oriented retrieval
- works well as an extra public source when you want more quote volume in `auto`

Best for:

- rewrite mode with API key configured
- category-led or mood-led prompt expansion

Tradeoff:

- richer keyword access requires an API key

## 5. API Ninjas Quotes

Link:

- https://api-ninjas.com/api/quotes

Why use it:

- category-based quote API with reliable structured responses
- useful when you want a second authenticated provider beyond ZenQuotes

Best for:

- rewrite mode with API key configured
- mapped categories like love, success, time, truth, and humor

Tradeoff:

- requires `X-Api-Key`

## Dialogue Sources

## 6. Hugging Face datasets-server

Links:

- https://huggingface.co/docs/dataset-viewer/en/search
- https://huggingface.co/docs/dataset-viewer/en/quick_start
- https://huggingface.co/datasets/sedthh/tv_dialogue

Why use it:

- lets the skill query public dialogue datasets over HTTP instead of downloading them first
- good for extracting conversational rhythm, scene pacing, and banter texture
- configurable through `MEAN_GIRL_DIALOGUE_HF_DATASETS`

Best for:

- chat mode
- TV or movie dialogue cadence
- retrieval-augmented roleplay when the user has no private conversation corpus

Default dataset:

- `sedthh/tv_dialogue`

## 7. Cornell Movie-Dialogs Corpus / ConvoKit

Links:

- https://www.cs.cornell.edu/~cristian/Cornell_Movie-Dialogs_Corpus.html
- https://convokit.cornell.edu/documentation/movie.html

Why use it:

- large fictional dialogue corpus with metadata and turn structure
- helpful as a reference corpus when you want to host your own custom endpoint

Best for:

- advanced chat integrations
- self-hosted dialogue retrieval
- offline expansion beyond the bundled seed set

## Advanced or Premium Option

## 8. Clip.Cafe

Links:

- https://clip.cafe/
- https://clip.cafe/api-docs/

Why use it:

- large movie and TV quote/transcript search product
- useful when transcript-level precision matters in a commercial setup

Best for:

- premium production environments
- teams that want a paid transcript provider instead of public corpus search

Tradeoff:

- paid API access

## Selection Heuristic

- Use `Auto` when you want the skill to pull from as many safe public sources as possible.
- Use `Local` when you need deterministic offline demos or tests.
- Use `Custom` when you already host a quote or dialogue endpoint.
- Use Hugging Face plus Wikiquote for chat texture; use QuoteGarden plus Quotable plus Wikiquote for rewrite texture.
- Treat ZenQuotes and API Ninjas as optional authenticated boosters, not hard dependencies.

## Copyright Rule

Use every network source as inspiration, not final copy. The final line should sound mean-girl, not source-derived.
