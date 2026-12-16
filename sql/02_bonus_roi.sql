WITH player_ggr AS (
    SELECT player_id, SUM(stake) - SUM(payout) AS ggr
    FROM bets
    GROUP BY player_id
),
first_dep AS (
    SELECT player_id, amount,
           ROW_NUMBER() OVER (PARTITION BY player_id
                              ORDER BY deposit_datetime) AS rn
    FROM deposits
),
bonus_cost AS (
    SELECT f.player_id,
           CASE WHEN f.amount > 100 THEN 100 ELSE f.amount END AS cost
    FROM first_dep f
    JOIN players p ON p.player_id = f.player_id
    WHERE f.rn = 1 AND p.took_welcome_bonus = 'Y'
)
SELECT ROUND(SUM(g.ggr), 2) AS revenue,
       ROUND(SUM(c.cost), 2) AS cost,
       ROUND(SUM(g.ggr) - SUM(c.cost), 2) AS net,
       ROUND(100.0 * (SUM(g.ggr) - SUM(c.cost)) / SUM(c.cost), 1) AS roi_pct
FROM bonus_cost c
LEFT JOIN player_ggr g ON g.player_id = c.player_id;
/*FINDING 1: The welcome bonus loses about €0.52 for every €1 it costs (ROI of −51.6%)

Bonus Takers cost an estimated €25,986 in bonuses but brought,
in only €12,589 in GGR (revenue after payouts), a net loss of €13,397.
99 of the 1,132 bonus takers deposited but never placed a single bet.
posited but never placed a single bet.

LIMITTATIONS FOUND:

The bonus cost is an assumption (100% match on the first deposit, capped at €100),
because the data has no bonus amount.
The results show that bonus takers are less valuable,
not that the bonus itself caused the loss.*/