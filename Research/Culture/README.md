# How the 10,000 lines were made

**[Six-round choreography sheet](Choreography.csv)** · [Rebuild the sheet](../../Encore/tests/CueSheet.py)

The new sheet lists every phrase, its 3D object and the movement used in the current build. A Remix ID of zero denotes a standard or weekly line or a possible model arrangement. For instance, search for *recycle bin* and compare how the same bin lands after different opening lines. **Story** assigns a separate motion seed from the full bar, so a repeated phrase can land at a different angle, scale and speed. The original research data below records the first planner's 54 prop codes. The expanded renderer now covers 115 object types across both banks.

[Browse the lines](Remix.csv) · [Open the reference counts](Pageviews.csv) · [Check the local delivery totals](Summary.json) · [Compare the existing bank](OriginalBank.csv)

The Remix tab contains 10,000 unique two-clause lines. A writer supplied 100 setups grouped by rhyme sound. Each setup has 10 possible online subjects and 10 possible endings in its group. The game assembles them by ID on the server. This gives 100 × 10 × 10 combinations. There are 100 source references, with 20 in each category. Many bars share a phrase. The figures describe the size of the menu and its possible delivery choices. They do not measure player demand, humor or retention.

## Why mix online culture with physical things?

- In a survey of 1,423 US teens ages 13–17, 85% reported playing video games and 41% played daily. That supported using recognizable actions like speedruns, rematches and emotes as setups. [Pew Research Center](https://www.pewresearch.org/internet/2024/05/09/teens-and-video-games-today/)
- In a separate US survey, 73% of teens visited YouTube daily. YouTube also reported that Roblox-related videos had passed one trillion views in 2025. We paired stream, clip, thumbnail and reaction jokes with a physical cue a viewer can see immediately. [Pew frequency table](https://www.pewresearch.org/chart/how-often-teens-visit-online-platforms/) · [YouTube Culture & Trends](https://blog.youtube/culture-and-trends/roblox-1-trillion/)
- Oxford University Press measured a 230% rise in use of the term brain rot from 2023 to 2024. Slang dates quickly, so four of the five filters start with a place, person, animal or object. People appear as textual allusions. A plane, apple or other prop supplies the visual. [Oxford University Press](https://corp.oup.com/news/brain-rot-named-oxford-word-of-the-year-2024/)
- Our separate [battle search study](../YouTube/README.md) found 29 short videos under five minutes in the highest-view 50, versus 23 among the other 450. Theatrical uploads account for much of that difference. The experiment here is a quick first payoff followed by an interactive match. Durations alone cannot establish causality.

## Public interest check

We requested January through December 2025 monthly article views for 100 handpicked English Wikipedia article titles. The dataset has 1,200 monthly counts totaling **133,889,674 views**. We used the Wikimedia per-article endpoint for all access methods and the user agent category. Each row contains its request URL. For instance, check [Capybara](https://wikimedia.org/api/rest_v1/metrics/pageviews/per-article/en.wikipedia/all-access/user/Capybara/monthly/20250101/20251231) or [Roblox](https://wikimedia.org/api/rest_v1/metrics/pageviews/per-article/en.wikipedia/all-access/user/Roblox/monthly/20250101/20251231).

| Category | Median annual views per title | Highest in this sample | Views |
|---|---:|---|---:|
| People | 2,093,642.5 | Cleopatra | 18,786,483 |
| Places | 1,480,790 | New York City | 5,528,929 |
| Animals | 797,294 | Capybara | 2,164,599 |
| Online | 343,713.5 | Roblox | 4,603,216 |
| Objects | 137,247.5 | Basketball | 1,202,390 |

Titles were chosen for wordplay and then measured. An article can refer to a broader concept than its joke. Redirects, spelling variants, spikes from current events, repeated requests and missing traffic on other language editions all affect this comparison. Wikipedia visitors are not a sample of Roblox players. Use these counts as a public-interest check. No percentage of users who recognize a joke can be inferred.

## What plays

Each category has 2,000 options. The median is 12 whitespace-separated words. The range is 8–18 words, and 9,801 lines have 7–15 words. The longest has 97 characters. The local planner produced 20,000 clause gestures across six movement types, six moods and 54 prop codes. The prop codes share model families. A valid in-time AI direction can override the initial choices.

The original bank export fixes the initial to C and the previous detail to Easy Win. Its 676 unique strings include 552 possible model arrangements. The combined export has 10,676 distinct texts. None matched the requested swear families or the suggested altered spelling in the literal screen. Roblox evaluates context and individual clips. These numbers cannot establish a filter pass rate. Review [the language notes](../YouTube/Language.md) before changing the word bank.

Run the [offline audit](audit.py) with a path to the Luau executable to compare both generated banks with the included CSVs and verify the pageview sums. The inputs are the game's actual Luau modules. No video audio or lyrics are used.
