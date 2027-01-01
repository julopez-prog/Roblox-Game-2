# How a room responds to a battle

[1,000 ranked video records](battles.csv) · [33 channel breakdowns](summary.csv) · [Recompute with Python](analyze.py) · [Search log](../YouTube/searches.csv)

## Two different formats in the same search

From the [English rap battle search](https://www.youtube.com/results?search_query=english+rap+battle) and its 113 related searches, the original collection yielded 1,752 distinct video IDs. The earlier study retained 500. For this pass we returned to the 1,041 eligible IDs and ranked the top 1,000 by observed views. The collection spans 33 channels, 471.1 hours of listed runtime and 3.225 billion accumulated views. Each CSV row links to the original result and the query that surfaced it.

| Sample | Videos | Median duration | Median views | Under 5 min | Over 20 min |
|---|---:|---:|---:|---:|---:|
| All | 1,000 | 26m 54s | 346,940 | 55 | 703 |
| Top 100 by views | 100 | 29m 28s | 5,270,772 | 34 | 57 |
| League or independent | 942 | 27m 48s | 315,548 | 5 | 703 |
| Top 100 within league group | 100 | 42m 23s | 3,399,422.5 | 0 | 93 |
| Theatrical | 58 | 3m 21.5s | 8,397,494.5 | 50 | 0 |

The channel mix changes the interpretation. The theatrical group accounts for 50 of 55 short uploads. Among the most viewed league uploads, 93 of 100 exceed 20 minutes. A short clip can showcase one payoff. A longer exchange has time for the room to remember a setup and hear a callback. For Encore, give a line a fast visual payoff while keeping a six-round exchange. The round count is the requested game format.

## What the audience contributes

| Evidence | Design inference for Encore |
|---|---|
| Battle performer Baba Brinkman describes how a host invites the crowd to evaluate the exchange, and how friends in the crowd may skew the result. [Participant account, p. 15](https://bababrinkman.com/wp-content/uploads/2019/06/prologue.pdf#page=15) | Introduce each challenger and let the audience participate. Keep automated crowd acting separate from voting. |
| Cecilia Cutler analyzes a televised MC duel where the competitors face one another and applause affects the decision. [Interaction study](https://benjamins.com/online/prag/articles/prag.17.1.01cut) | Keep faces, gestures and the people backing each rapper in one view. Show the audience response after the punchline. |
| Jooyoung Lee's fieldwork describes physical cues and bystander humor that maintain playful rivalry. [Social Problems](https://doi.org/10.1525/sp.2009.56.3.578) | Play the impact as physical comedy. Restore the floor and the opponent before the next turn. Reserve booing for a negative audience verdict on the bar. |
| Campos discusses the audience rewarding creative disses, rhyme and comedy in a study of verbal duels. [Study, p. 10](https://www.english.upenn.edu/sites/www.english.upenn.edu/files/intersections-campos-hawaii_kine_critical_hip_hops_studies.pdf#page=10) | Give a laugh, a surprised lean and a roar different timing and poses. Show a specific object or visual pun from the setup and change it for the payoff. |

## Boundaries

This is a metadata analysis of 1,000 video records plus qualitative research. The listed runtime is a sum of durations. No one claims to have watched or manually coded every performance. No audio, lyrics or captions were downloaded. No rate of laughs, boos, gestures or hosting styles is inferred from title data. The records may include repeat matchups or edited uploads. Channel, duration and versus-title filters are proxies. See the [screening rules](../YouTube/README.md#method). View counts are a frozen snapshot and cannot isolate a causal effect of duration.
