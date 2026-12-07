---
title: 3D Model Search
description: Quality tuning on a 3D model search system.
---
I worked on a search system where the goal was to allow users to query for 3D models. I pulled a set of about 150K models and the associated metadata from the [Objaverse](https://objaverse.allenai.org/explore/) dataset. I compressed and stored the models in S3, and stored the metadata in Elasticsearch, which had fields like name, description, keywords, like count, etc. There were two tricky challenges to work through. One, returning results that were semantically meaningful, and two, ordering results by their quality.

The first challenge was that the initial Elasticsearch query didn't assess groups of words, so a search for "ferris wheel" returned car wheels since the word "wheel" equally matched against "car wheel", which had more records in the underlying dataset. This is a problem with **candidate generation**, where the set of records being identified are low quality, given the prompt. Elasticsearch has a mechanism for dealing with this, called match\_phrase. Here is what that looks like

```json
{
    "query": {
        "bool": {
            "should": [
                "match_phrase": {"description": {"query": "ferris wheel"}}
            ],
        }
    },
}
```

This resulted in greatly improved search quality / candidate generation.

<div class="figure-row">
  <img src="/assets/3d_model_search/1.png" alt="Search results for &quot;ferris wheel&quot; showing four ferris wheel models">
  <img src="/assets/3d_model_search/2.png" alt="Search results for &quot;car wheel&quot; showing four car wheel models">
</div>

The second challenge was about reordering the generated candidates so that the higher quality 3D models were higher in the results, called **reranking**. For this, I took an approach common in the vector search world, called similarity cosine distance. The idea is to compute embeddings for every search candidate, and reorder them based on the vector distance between them and the prompt embedding vector. The information used as input into the embedding calculation is very important. I used the concatenation of name, description, and keywords. This wasn't necessarily always positive because some of the descriptions had information that didn't describe the model itself. For example, when a description included historical context, it tended to hurt that record's rerank score. Here's a function that uses the [Spacy library](https://spacy.io/) to compute and compare embeddings.

```python
model = "en_core_web_lg-3.6.0"
nlp = spacy.load(model)

def rerank(prompt, candidates):
    prompt_embedding = nlp.pipe(prompt)
    embeddings = [doc.vector for doc in nlp.pipe(candidates)]
    distances = []
    for i in range(len(embeddings)):
        distance = compute_similarity(prompt_embedding, embeddings[i])
        distances.append(distance)
    reranked_candidates = sorted(candidates, key=lambda x: distances[candidates.index(x)])
    return reranked_candidates
```

This allowed me to compare the results with reranking (left) and without (right), like the search below for "treasure chest".

<div class="figure-row">
  <img src="/assets/3d_model_search/3.png" alt="Top four &quot;treasure chest&quot; results with reranking">
  <img src="/assets/3d_model_search/4.png" alt="Top four &quot;treasure chest&quot; results without reranking">
</div>

These are just a sample of the techniques I used to assess search quality. While I was going through this process, I analyzed the quality of any given change using a measurement called Normalized Discounted Cumulative Gain (NDCG). This is a calculation of rank quality that applies a single number to a dataset of search results based on true and false positives, and the order in which they appear. For example, \[ TP, TP, **FP**, TP \] scores lower than \[ TP, TP, TP, **FP** \] because an FP came before a TP in the first case. It's worth calling out that determining if a given search result is a true or false positive is subjective and difficult to systematically measure.

This was a measure of **precision**, because it looks at the quality of the candidates returned. However, it is *not* a measure of **recall**, which examines the set of candidates that exist in the global dataset returned by the query. Different search use cases value precision vs recall differently, which is always a trade off. In the extreme, you can achieve perfect recall by returning the entire dataset, at expense of precision (and performance). In our use case, we valued precision over recall because we wanted as many of the hits to be usable as possible.

Here's some cat models!

![A grid of fifteen 3D cat models returned by search](/assets/3d_model_search/5.png)
