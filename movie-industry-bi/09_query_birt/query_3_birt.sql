-- 3) Quali paesi producono più film, qual è la media voto dei loro prodotti e qual è il budget medio speso per film?

SELECT 
    j.production_country AS Country,
    COUNT(*) AS Number_Movies,
    ROUND(AVG(f.vote_average), 2) AS Average_Vote,
    ROUND(SUM(f.budget) /  COUNT(*), 0) AS Average_Budget
FROM 
    fact_movie f
JOIN 
    dim_junk_dimension j ON f.id_junk_dimension = j.id_junk
WHERE 
    j.production_country IS NOT NULL 
	AND j.production_country != ''
	AND j.production_country != "0"
GROUP BY 
    j.production_country
ORDER BY Number_Movies DESC
