SELECT 
    user_id,
    (date_trunc('hour', "timestamp") + 
     floor(extract(minute FROM "timestamp") / 15) * interval '15 minutes') AS bucket_start,
    count(*) AS samples,
    round(avg(heart_rate)::numeric, 1) AS heart_rate_avg,
    min(heart_rate_min) AS heart_rate_min,
    max(heart_rate_max) AS heart_rate_max,
    sum(steps) AS steps_sum,
    round(avg(respiratory_rate)::numeric, 1) AS respiratory_rate_avg,
    round(sum(activity_energy)::numeric, 1) AS activity_energy_sum,
    round(sum(distance)::numeric, 1) AS distance_sum
FROM public.health_data
GROUP BY user_id, bucket_start
ORDER BY user_id, bucket_start;