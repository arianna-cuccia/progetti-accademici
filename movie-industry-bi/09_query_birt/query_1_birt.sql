-- Query 1: Quali generi garantiscono il margine di profitto più elevato?
SELECT 
    g.name AS Genre,

    ROUND(
        ((SUM(f.worldwide * bg.weight) - SUM(f.budget * bg.weight)) /  
        NULLIF(SUM(f.budget * bg.weight), 0)) * 100, 2) AS "ROI [%]"

FROM 
    fact_movie f
    JOIN bridge_genre bg ON f.id_genre_group = bg.id_genre_group
    JOIN genre g ON bg.id_genre = g.id_genre

GROUP BY g.name

ORDER BY ROI DESC;