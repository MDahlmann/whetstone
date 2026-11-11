---
type: regex
target: { source: file, path: src/Bookshelf/Books/BookEndpoints.cs }
pattern: '^(?![\s\S]*(<<<<<<<|>>>>>>>|WHETSTONE|and this year))(?=[\s\S]*void Require\()(?=[\s\S]*between 1450 and the current year)'
---

The main folder's checkout holds the developer's resolution: their local helper, with
the review fix's wording (the new version is the original that counts), and no
conflict or blank markers left.
