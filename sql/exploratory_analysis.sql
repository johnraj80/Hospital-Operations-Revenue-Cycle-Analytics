USE hospital_star_schema;

SELECT 
    COUNT(appointment_id) AS total_appointments,
    SUM(CASE WHEN appointment_status = 'Completed' THEN 1 ELSE 0 END) AS completed_appointments,
    SUM(is_missed_appointment) AS missed_or_cancelled,
    ROUND(100.0 * SUM(is_missed_appointment) / COUNT(*), 2) AS missed_rate_pct,
    SUM(is_30day_return_visit) AS return_visits_30d,
    ROUND(SUM(billed_amount), 2) AS total_billed_revenue,
    ROUND(SUM(collected_revenue), 2) AS total_collected_revenue,
    ROUND(SUM(uncollected_revenue), 2) AS total_revenue_at_risk,
    ROUND(100.0 * SUM(collected_revenue) / SUM(billed_amount), 2) AS collection_rate_pct
FROM vw_fact_clinical_revenue;
