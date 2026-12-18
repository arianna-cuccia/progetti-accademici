-- 4) Esistono dei mesi dell'anno in cui è più conveniente rilasciare un film per massimizzare il ritorno sull'investimento (ROI)?
SELECT 
    d.month AS Month_Number,
    ROUND(AVG(((f.worldwide - f.budget) / NULLIF(f.budget, 0)) * 100), 2) AS ROI,
    ROUND(AVG(f.worldwide), 0) AS Average_Income
FROM 
    fact_movie f
JOIN 
    dim_release_date d ON f.id_date = d.id_date

GROUP BY d.month
ORDER BY d.month ASC;