-- 5) Quali sono le 10 compagnie di produzione più redditizie e la popolarità media dei loro film?
SELECT 
    cp.name AS Production_Company,
    
    ROUND(SUM((f.worldwide - f.budget) * bcp.weight), 0) AS Total_Profit,

    ROUND(AVG(f.popularity), 2) AS Average_Popularity,

    COUNT(*) AS Number_Producted_Movies

FROM 
    fact_movie f
JOIN 
    bridge_company_production bcp ON f.id_comp_prod_group = bcp.id_comp_prod_group
JOIN 
    company_production cp ON bcp.id_comp_prod = cp.id_company
WHERE 
    f.budget > 0 AND f.worldwide > 0
GROUP BY 
    cp.name

ORDER BY 
    Total_Profit DESC
LIMIT 10;