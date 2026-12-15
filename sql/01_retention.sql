WITH cohorts AS (
    SELECT player_id,
        DATEFROMPARTS(YEAR(registration_date), MONTH(registration_date), 1) AS cohort_month
    FROM dbo.players
),
activity AS (
    SELECT DISTINCT player_id,
        DATEFROMPARTS(YEAR(bet_datetime), MONTH(bet_datetime), 1) AS activity_month
    FROM dbo.bets
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(*) AS players
    FROM cohorts
    GROUP BY cohort_month
),
retention AS (
    SELECT c.cohort_month,
        DATEDIFF(MONTH, c.cohort_month, a.activity_month) AS month_number,
        COUNT(*) AS active_players
    FROM cohorts c
    JOIN activity a ON a.player_id = c.player_id
    GROUP BY c.cohort_month, DATEDIFF(MONTH, c.cohort_month, a.activity_month)
)
SELECT s.cohort_month, s.players,
    CASE WHEN DATEADD(MONTH, 1, s.cohort_month) <= (SELECT MAX(activity_month) FROM activity)
        THEN CAST(100.0 * SUM(CASE WHEN r.month_number = 1 THEN r.active_players ELSE 0 END) / s.players AS DECIMAL(5,1))
    END AS month_1_pct,
    CASE WHEN DATEADD(MONTH, 2, s.cohort_month) <= (SELECT MAX(activity_month) FROM activity)
        THEN CAST(100.0 * SUM(CASE WHEN r.month_number = 2 THEN r.active_players ELSE 0 END) / s.players AS DECIMAL(5,1))
    END AS month_2_pct,
    CASE WHEN DATEADD(MONTH, 3, s.cohort_month) <= (SELECT MAX(activity_month) FROM activity)
        THEN CAST(100.0 * SUM(CASE WHEN r.month_number = 3 THEN r.active_players ELSE 0 END) / s.players AS DECIMAL(5,1))
    END AS month_3_pct
FROM cohort_sizes s
LEFT JOIN retention r ON r.cohort_month = s.cohort_month
GROUP BY s.cohort_month, s.players
ORDER BY s.cohort_month;