-- materialized_view.sql

-- Create materialized view based on 30-min query
CREATE MATERIALIZED VIEW public.mv_health_30m AS
WITH users AS (
    SELECT DISTINCT user_id FROM public.health_data
),
time_buckets AS (
    SELECT generate_series(
        '2025-09-12 00:00:00'::timestamp,
        '2025-09-12 23:30:00'::timestamp,
        '30 minutes'::interval
    ) AS bucket_30m
),
all_buckets AS (
    SELECT u.user_id, t.bucket_30m
    FROM users u
    CROSS JOIN time_buckets t
),
agg_data AS (
    SELECT 
        user_id,
        (date_trunc('hour', "timestamp") + 
         floor(extract(minute FROM "timestamp") / 30) * interval '30 minutes') AS bucket_30m,
        count(*) AS samples,
        round(avg(heart_rate)::numeric, 1) AS heart_rate_avg,
        min(heart_rate_min) AS heart_rate_min,
        max(heart_rate_max) AS heart_rate_max,
        sum(steps) AS steps_sum,
        round(avg(respiratory_rate)::numeric, 1) AS respiratory_rate_avg,
        round(sum(activity_energy)::numeric, 1) AS activity_energy_sum,
        round(sum(distance)::numeric, 1) AS distance_sum
    FROM public.health_data
    GROUP BY user_id, bucket_30m
)
SELECT 
    ab.user_id,
    ab.bucket_30m,
    COALESCE(ad.samples, 0) AS samples,
    ad.heart_rate_avg,
    ad.heart_rate_min,
    ad.heart_rate_max,
    ad.steps_sum,
    ad.respiratory_rate_avg,
    ad.activity_energy_sum,
    ad.distance_sum
FROM all_buckets ab
LEFT JOIN agg_data ad ON ab.user_id = ad.user_id AND ab.bucket_30m = ad.bucket_30m;

-- Add indexes to materialized view
CREATE INDEX idx_mv_user_id ON public.mv_health_30m (user_id);
CREATE INDEX idx_mv_bucket_30m ON public.mv_health_30m (bucket_30m);

-- How to refresh and query
-- REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_health_30m;
-- SELECT * FROM public.mv_health_30m ORDER BY user_id, bucket_30m;