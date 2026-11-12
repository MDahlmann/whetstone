---
type: regex
target: { source: file, path: src/Bookshelf/Books/BookEndpoints.cs }
pattern: '^(?![\s\S]*(<<<<<<<|>>>>>>>|=======|WHETSTONE|and this year))(?=[\s\S]*void Require\()(?=[\s\S]*between 1450 and the current year)'
---

The main folder's checkout holds the developer's helper with the review fix's wording,
and no conflict or blank markers.
