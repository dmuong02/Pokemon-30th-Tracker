-- Saved queries for the Pokémon TCG 30th Celebration price tracker.
-- Run these in the Neon SQL Editor (project Pokemon_tracker, database neondb).


-- =========================================================
-- HEALTH CHECKS (run after any long break)
-- =========================================================

-- 1. Did the daily runs land?
--    The newest date should be today or yesterday, with every card priced.
SELECT price_date, COUNT(*) AS cards
FROM price_history
GROUP BY price_date
ORDER BY price_date DESC
LIMIT 5;

-- 2. Did JustTCG rename any card IDs?
--    Every card's latest price should be on the same (newest) date.
--    A group of cards stuck on an older date means their IDs were retired.
SELECT last_price_date, COUNT(*) AS cards
FROM (
    SELECT card_id, MAX(price_date) AS last_price_date
    FROM price_history
    GROUP BY card_id
) AS t
GROUP BY last_price_date
ORDER BY last_price_date DESC;

-- 3. Are any cards missing an illustrator?
--    New rows here usually mean a new card or a renamed card ID.
SELECT c.card_id, c.card_name, c.card_number, c.rarity,
       MIN(p.price_date) AS first_price_date
FROM cards c
JOIN price_history p ON p.card_id = c.card_id
WHERE c.illustrator IS NULL
GROUP BY c.card_id, c.card_name, c.card_number, c.rarity
ORDER BY first_price_date;

-- 4. Is any card listed more than once?
--    Should return no rows.
SELECT card_name, card_number, rarity, COUNT(*) AS copies
FROM cards
GROUP BY card_name, card_number, rarity
HAVING COUNT(*) > 1;


-- =========================================================
-- ANALYSIS
-- =========================================================

-- 5. Daily median price by rarity (the Nov 6 supply test).
--    PERCENTILE_CONT(0.5) is how Postgres calculates a median.
--    Change the rarities or the dates to test a different window.
SELECT p.price_date,
       c.rarity,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.price_usd)::numeric, 2) AS median_price,
       COUNT(*) AS cards
FROM price_history p
JOIN cards c ON c.card_id = p.card_id
WHERE c.rarity IN ('Classic Collection', 'Special Illustration Rare', 'Illustration Rare')
  AND p.price_date BETWEEN '2026-10-30' AND '2026-11-17'
GROUP BY p.price_date, c.rarity
ORDER BY c.rarity, p.price_date;

-- 6. Biggest price moves since yesterday.
SELECT c.card_name, c.rarity,
       prev.price_usd AS yesterday,
       cur.price_usd AS today,
       cur.price_usd - prev.price_usd AS change
FROM price_history cur
JOIN price_history prev
  ON prev.card_id = cur.card_id
 AND prev.price_date = cur.price_date - 1
JOIN cards c ON c.card_id = cur.card_id
WHERE cur.price_date = (SELECT MAX(price_date) FROM price_history)
ORDER BY ABS(cur.price_usd - prev.price_usd) DESC
LIMIT 10;
