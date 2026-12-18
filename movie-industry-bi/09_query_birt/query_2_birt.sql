-- Query 2:	Quali sono i 10 migliori attori che garantiscono i maggiori incassi al botteghino?
SELECT 
    a.name AS Actor,
    ROUND(SUM(f.worldwide * ba.weight), 2) AS Worldwide_Income
FROM 
    fact_movie f
JOIN 
    bridge_actor ba ON f.id_actor_group = ba.id_actor_group
JOIN 
    actor a ON ba.id_actor = a.id_actor
GROUP BY 
    a.name
ORDER BY Worldwide_Income DESC
LIMIT 10;