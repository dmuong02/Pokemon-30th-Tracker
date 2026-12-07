# Pokémon TCG 30th Celebration Price Tracker

I built this project to track the market prices of every card in Pokémon TCG's 30th Celebration set, which came out on September 16, 2026. A Python script collects prices every day and stores them in a PostgreSQL database, and I use SQL and Tableau to look at how the prices change.

**[View the dashboard on Tableau Public](https://public.tableau.com/views/PokmonTCG30thCelebrationPriceTracker/PriceTracker)**

![Dashboard preview](images/dashboard.png)

## What I Wanted to Find Out

1. How do card prices change in the weeks after a set is released?
2. What makes one card worth more than another: its rarity, the Pokémon, or the artwork?

## What I Found (as of December 6, 2026)

- Prices fell for almost every card after release. The cheapest cards (Commons and Rares) dropped from about $0.90 to about $0.20 the day after release and have stayed there.
- The most valuable new cards kept falling for about two months. Futuristic Rares fell from about $190 to about $31, and Special Illustration Rares from about $117 to about $34.
- By late November the slide had mostly stopped. From November 24 to December 6, Special Illustration Rares, Futuristic Rares, and Classic Collection cards each rose about 10%, while the cheaper rarities stayed flat.
- Illustration Rares dropped from about $10 to about $5 in early October, around when the October 2 products (Booster Bundles and Mini Tins) came out, and are now about $2. The timing lines up, but I can't prove the new products caused it.
- The three hidden "RGB Mew" cards are by far the most valuable cards in the set, worth about $3,300 to $4,200 each.
- Artwork still matters, but every Pikachu has lost value. All 30 Pikachu Rares are cheaper than on release day. Shinji Kanda's is still the most valuable at about $2, three times the next one.

## Did New Supply Lower Classic Collection Prices?

The November 6 Ultra-Premium Collections were the only product that guaranteed Classic Collection cards, so I expected those prices to drop. To check, I compared the Classic Collection against two rarities that got no new supply on November 6, which works as a baseline.

| Rarity | Oct 30 → Nov 6 | Nov 6 → Nov 17 |
|---|---|---|
| Classic Collection (new supply) | −14% | −25% |
| Special Illustration Rare (baseline) | −5% | −21% |
| Illustration Rare (baseline) | −6% | −27% |

Classic Collection prices did fall 25% after November 6, but the baseline rarities fell about as much. So the drop looks like a set-wide decline, not something the new supply caused. The Classic Collection was also already falling faster before the release. This compares median prices over one short window, so other things, like the overall market cooling off, could explain the whole decline.

## How It Works

1. **Collect:** `fetch_prices.py` requests prices for all 191 cards from the JustTCG API and saves the results to a JSON file.
2. **Clean and load:** `load_prices.py` cleans the data (for example, separating card names from card numbers) and loads it into three tables in a Neon PostgreSQL database: `sets`, `cards`, and `price_history`.
3. **Automate:** GitHub Actions runs both scripts every morning, so new prices are added without me running anything.
4. **Add artist info:** `fetch_tcgdex.py` and `match_cards.py` pull each card's illustrator from a second API (TCGdex) and match it to the right card in my database.
5. **Analyze:** I wrote SQL views that compare each card's release-day price with its latest price, exported them to CSV, and built the dashboard in Tableau Public.

Three things I made sure of:

- Running the scripts again updates existing rows instead of creating duplicates, because each card can only have one price per day in the database.
- Each run re-downloads the last 30 days of prices, so if a daily run is missed, the next one fills in the gap.
- I run a few health-check queries (saved in `SQL/analysis_queries.sql`) to catch missed days, renamed card IDs, missing illustrators, and duplicate cards.

## Choosing a Data Source

I tested three APIs before starting:

- **pokemontcg.io** didn't have prices for recent sets and sometimes returned errors.
- **TCGdex** didn't have prices for this set yet, so I used it for artist names instead.
- **JustTCG** had daily prices going back to release day, so I used it for prices.

## Limitations

- Prices are market averages, not individual sales, and release-day prices are based on only a few sales.
- I assumed all 30 Pikachu cards are equally easy to pull from packs. If some are rarer, that could explain part of the price difference.
- Only 2 cards are Futuristic Rares, so I can't draw strong conclusions about that rarity.
- The raw price data isn't included in this repo because JustTCG's terms don't allow sharing it.
- The three “RGB Mew” secret rares aren’t on official card lists. JustTCG began tracking them between September 25 and October 7, so they have no release-day prices and are excluded from the price-since-release chart.
- In early October, JustTCG changed its card IDs, which created duplicate cards in my database. I matched the old and new IDs using TCGplayer product IDs, copied over the illustrator data, and removed the duplicates.

## What I Learned

- Working with APIs: reading documentation, requesting results page by page, and staying under rate limits.
- Designing database tables and writing SQL joins, views, and window functions for analysis.
- Scheduling scripts with GitHub Actions and keeping API keys private with secrets.
- Matching data between two sources that name the same cards differently.
- Testing a possible cause by comparing against a baseline group, instead of looking at one group alone.
- Choosing chart types in Tableau, like using a log scale when prices range from $0.10 to $300.

## Tools

Python (requests, psycopg2) · PostgreSQL (Neon) · SQL · GitHub Actions · Tableau Public

## What's Next

The last scheduled product wave came out on December 4, so this write-up covers the full release period. The pipeline still collects prices every day, so the dashboard can be refreshed with newer data at any time.
