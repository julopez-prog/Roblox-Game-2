# English battle video study

Public search metadata collected on 1 January 2027 UTC. Start with [the supplied search](https://www.youtube.com/results?search_query=english+rap+battle). Inspect [the 500 ranked records](videos.csv), [search log](searches.csv), [source observations](observations.json) or [writing rules](Language.md).

## The high-view split

| Sample | Videos | Median views | Median length | Under 5 min | ≥1M | ≥10M |
|---|---:|---:|---:|---:|---:|---:|
| All selected | 500 | 1,188,641.0 | 32.34 min | 52 | 290 | 32 |
| Top 50 | 50 | 32,330,662.5 | 3.91 min | 29 | 50 | 32 |
| Remaining 450 | 450 | 1,065,470.0 | 33.28 min | 23 | 240 | 0 |
| League proxy | 444 | 1,074,388.0 | 34.10 min | 3 | 239 | 4 |
| Theatrical proxy | 56 | 10,191,606.5 | 3.33 min | 49 | 51 | 28 |

The top 50 include 31 theatrical uploads. Packaging and audience composition differ sharply across the two types. Short-form performance is overrepresented near the top. This comparison cannot tell us that shortening a battle creates views. For BARBREAK, test an immediate practice button and a fast visual payoff while retaining three rounds for competition. Judge the result with time to first delivery, completion and rematches.

### Most viewed in the sample

1. [SNOW WHITE vs ELSA: Princess Rap Battle (Whitney Avalon ft. Katja Glieson) *explicit*](https://www.youtube.com/watch?v=gcrQvoCzs80) · Whitney Avalon · 285,174,042 views · 2:21
2. [Steve Jobs vs Bill Gates. Epic Rap Battles of History](https://www.youtube.com/watch?v=njos57IJf-0) · ERB · 163,539,425 views · 2:48
3. [Rasputin vs Stalin. Epic Rap Battles of History](https://www.youtube.com/watch?v=ZT2z0nrsQ8o) · ERB · 143,554,144 views · 3:38
4. [Albert Einstein vs Stephen Hawking. Epic Rap Battles of History](https://www.youtube.com/watch?v=zn7-fVtT16k) · Nice Peter · 139,998,775 views · 2:36
5. [Darth Vader vs Hitler. Epic Rap Battles of History](https://www.youtube.com/watch?v=AFA-rOls8YA) · Nice Peter · 130,156,364 views · 1:41

### Most viewed from the league group

1. [KOTD - Oxxxymiron (RU) vs Dizaster (USA) | #WDVII](https://www.youtube.com/watch?v=ldK9qvRBkMI) · King Of The Dot Entertainment · 16,169,014 views · 51:20
2. [SHOTTY HORROH VS ARSONAL | Don't Flop Rap Battle](https://www.youtube.com/watch?v=eFQcyAHCT9s) · Don't Flop Entertainment · 14,954,387 views · 36:24
3. [KOTD - Rap Battle - Conceited vs Dumbfoundead | #Blackout5](https://www.youtube.com/watch?v=PRPqpDa7k4E) · King Of The Dot Entertainment · 12,264,243 views · 22:46
4. [TSU SURF VS HITMAN HOLLA SMACK/ URL | URLTV](https://www.youtube.com/watch?v=_PFpLKgDyTU) · Ultimate Rap League · 10,550,528 views · 48:49
5. [LOADED LUX VS CHARLIE CLIPS SMACK/ URL | URLTV](https://www.youtube.com/watch?v=Aqpd53Zncyw) · Ultimate Rap League · 9,368,875 views · 1:01:18

## Language observations

10 of 500 titles included the substring explicit, including 7 in the top 50. 0 of 500 matched any of three requested profanity families as whole words in titles. That does not measure spoken words, YouTube moderation or Roblox acceptance. No official word-by-word pass rates were located. The independent game bank uses original setups, punchlines and tags.

## Method

- 114 public result pages gave 1,752 unique IDs with numeric view counts. We used the first occurrence per ID. The supplied search was expanded with English-language leagues, channels and matchup queries. The first page was fetched immediately before the batch. Its time records ingestion.
- Require a versus marker and a parsed runtime from 60 seconds through two hours. Screen recognized battle channel names and reject common reaction, recap, trailer, interview, prediction, face-off and commentary terms. 1041 IDs passed. Retain the 500 highest view counts across 25 channels. The list is a ranked search sample, not a global top 500.
- Theatrical proxy uses ERB, Nice Peter, Freshy Kanal, Whitney Avalon, Eddiefrb and THECAREEROFSUPAHOTFIRE. Remaining selected channels are grouped as league or independent battles. This is an approximate channel classification. Language is inferred from the search and channel. Mixed-language clips, edits and side content can survive. No audio or caption language was individually verified.
- Run <code>python analyze.py</code> here to reproduce the summaries from this frozen sample. Counts are per video. No audio, transcripts, titles from this list, images or third-party personalities are imported into game content.
