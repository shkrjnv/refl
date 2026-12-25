# Built-in books

Five collections, 25 original texts for A2–B2 (300–400 words each) with four questions about each text. All are written for refl; `THIRD_PARTY.md` says what the facts were checked against. Texts and close paraphrases of books under copyright do not go here: the repository is public.

To add a graded reader, put it in `content/books/<slug>/` (`source.md` or `book.ncl`). Add its license record to `THIRD_PARTY.md` and `content/LICENSE`, then run `just books`. `book-build` skips files in this folder and reads only subfolders.

Ids already in `content/book-versions.lock` stay reserved: the lock is append-only, so book marks never point at a reused id. The former starter readers are now `book-build`'s test fixtures (`tools/book-build/tests/fixtures/books`).

Five more collections, 36 articles of about 1,500 words, come from Frontiers for Young Minds under CC BY 4.0 (B2). `python3 tools/articles-import/frontiers.py tools/articles-import/frontiers.tsv content/books` writes them; to add an article, add a line with its DOI to the list. They have no questions yet.
