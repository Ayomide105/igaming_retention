WITH player_ggr AS (
    SELECT player_id,
           SUM(stake) - SUM(payout) AS ggr
    FROM bets
    GROUP BY player_id
)
SELECT p.channel,
       COUNT(*) AS players,
       ROUND(SUM(COALESCE(g.ggr, 0)), 2) AS total_ggr,
       ROUND(AVG(COALESCE(g.ggr, 0)), 2) AS ltv_per_player
FROM players p
LEFT JOIN player_ggr g ON g.player_id = p.player_id
GROUP BY p.channel
ORDER BY ltv_per_player DESC;