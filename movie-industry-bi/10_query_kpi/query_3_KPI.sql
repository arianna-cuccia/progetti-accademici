SELECT 
    ROUND(AVG(f.vote_average), 2) AS Avg_Vote_Universal

FROM 
    fact_movie f
JOIN 
    bridge_company_production bcp ON f.id_comp_prod_group = bcp.id_comp_prod_group
JOIN 
    company_production cp ON bcp.id_comp_prod = cp.id_company

WHERE 
    cp.name = 'Universal Pictures';
    
-- Query ripetuta anche per ('Walt Disney Pictures', 'Marvel Studios', 'Columbia Pictures')