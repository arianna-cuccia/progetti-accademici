-- 1) KPI: Indice di internazionalizzazione
SELECT
    ROUND((SUM(f.international) / NULLIF(SUM(f.worldwide), 0)) * 100, 2) AS Export_Share_2015
FROM fact_movie f
JOIN dim_release_date d ON f.id_date = d.id_date

WHERE f.worldwide > 0
AND d.year = 2015;