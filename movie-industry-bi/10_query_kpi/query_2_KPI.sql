SELECT 
    ROUND((SUM(CASE WHEN f.worldwide > f.budget THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100, 2) AS Hit_Rate_Action
FROM 
    fact_movie f
JOIN 
    bridge_genre bg ON f.id_genre_group = bg.id_genre_group
JOIN 
    genre g ON bg.id_genre = g.id_genre

WHERE 
    f.budget > 0  
    AND g.name = 'Action'; 

-- Query ripetuta per tutti gli altri generi analizzati ('Fantasy', 'Horror', 'Musical' 'Thriller', 'War')
