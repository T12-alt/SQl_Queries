-- Level 5 DataLemur Solutions

-- 1. Top Cities with Completed Trades
SELECT u.city, COUNT(t.order_id) AS total_orders
FROM trades t
JOIN users u ON t.user_id = u.user_id
WHERE t.status = 'Completed'
GROUP BY u.city
ORDER BY total_orders DESC
LIMIT 3;

-- 2. Laptop vs Mobile Viewership
SELECT
    SUM(CASE WHEN device_type = 'laptop' THEN 1 ELSE 0 END) AS laptop_views,
    SUM(CASE WHEN device_type IN ('tablet','phone') THEN 1 ELSE 0 END) AS mobile_views
FROM viewership;

-- 3. Teams Power Users
SELECT sender_id, COUNT(*) AS message_count
FROM messages
WHERE sent_date >= '2022-08-01'
  AND sent_date < '2022-09-01'
GROUP BY sender_id
ORDER BY message_count DESC
LIMIT 2;

-- 4. Histogram of Tweets
WITH user_tweets AS (
    SELECT user_id, COUNT(*) AS tweet_bucket
    FROM tweets
    WHERE EXTRACT(YEAR FROM tweet_date)=2022
    GROUP BY user_id
)
SELECT tweet_bucket, COUNT(*) AS users_num
FROM user_tweets
GROUP BY tweet_bucket
ORDER BY tweet_bucket;

-- 5. Duplicate Job Listings
WITH duplicate_jobs AS (
    SELECT company_id
    FROM job_listings
    GROUP BY company_id, title, description
    HAVING COUNT(*) > 1
)
SELECT COUNT(DISTINCT company_id) AS duplicate_companies
FROM duplicate_jobs;

-- 6. Days Between First and Last Post
SELECT user_id,
       DATE(MAX(post_date)) - DATE(MIN(post_date)) AS days_between
FROM posts
WHERE EXTRACT(YEAR FROM post_date)=2021
GROUP BY user_id
HAVING COUNT(*) >= 2;

-- 7. CTR Rate
SELECT app_id,
       ROUND(
           100.0 * SUM(CASE WHEN event_type='click' THEN 1 ELSE 0 END)
           / SUM(CASE WHEN event_type='impression' THEN 1 ELSE 0 END),2
       ) AS ctr
FROM events
WHERE EXTRACT(YEAR FROM timestamp)=2022
GROUP BY app_id;

-- 8. User Third Transaction
WITH ranked_transactions AS (
    SELECT *,
           ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY transaction_date) AS rn
    FROM transactions
)
SELECT user_id, spend, transaction_date
FROM ranked_transactions
WHERE rn = 3;

-- 9. Latest Purchase Count
WITH latest_transactions AS (
    SELECT user_id,
           transaction_date,
           COUNT(product_id) AS purchase_count,
           RANK() OVER(PARTITION BY user_id ORDER BY transaction_date DESC) AS rnk
    FROM user_transactions
    GROUP BY user_id, transaction_date
)
SELECT transaction_date, user_id, purchase_count
FROM latest_transactions
WHERE rnk = 1
ORDER BY transaction_date;

-- 10. Final Account Balance
SELECT account_id,
       SUM(CASE
             WHEN transaction_type='Deposit' THEN amount
             WHEN transaction_type='Withdrawal' THEN -amount
           END) AS final_balance
FROM transactions
GROUP BY account_id;

-- 11. Unfinished Parts
SELECT part, assembly_step
FROM parts_assembly
WHERE finish_date IS NULL;

-- 12. Second Day Confirmation
SELECT e.user_id
FROM emails e
JOIN texts t ON e.email_id=t.email_id
WHERE t.signup_action='Confirmed'
  AND t.action_date = e.signup_date + INTERVAL '1 day';

-- 13. 3-Day Rolling Average
SELECT user_id,
       tweet_date,
       ROUND(
           AVG(tweet_count) OVER(
               PARTITION BY user_id
               ORDER BY tweet_date
               ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
           ),2
       ) AS rolling_avg_3d
FROM tweets;

-- 14. Highest Grossing Products
WITH product_sales AS (
    SELECT category, product, SUM(spend) AS total_spend
    FROM product_spend
    WHERE EXTRACT(YEAR FROM transaction_date)=2022
    GROUP BY category, product
),
ranked_products AS (
    SELECT *,
           RANK() OVER(PARTITION BY category ORDER BY total_spend DESC) AS rnk
    FROM product_sales
)
SELECT category, product, total_spend
FROM ranked_products
WHERE rnk <= 2;

-- 15. Top Spotify Artists
WITH artist_appearances AS (
    SELECT a.artist_name, COUNT(*) AS appearance_count
    FROM artists a
    JOIN songs s ON a.artist_id=s.artist_id
    JOIN global_song_rank g ON s.song_id=g.song_id
    WHERE g.rank <= 10
    GROUP BY a.artist_name
)
SELECT artist_name,
       DENSE_RANK() OVER(ORDER BY appearance_count DESC) AS artist_rank
FROM artist_appearances;

-- 16. Activation Rate
SELECT ROUND(
    COUNT(DISTINCT CASE WHEN t.signup_action='Confirmed' THEN e.email_id END) * 1.0
    / COUNT(DISTINCT e.email_id), 2
) AS confirm_rate
FROM emails e
LEFT JOIN texts t ON e.email_id=t.email_id;

-- 17. Spotify Cumulative Song Plays
WITH weekly_plays AS (
    SELECT user_id, song_id, COUNT(*) AS plays
    FROM songs_weekly
    WHERE listen_time <= '2022-08-04 23:59:59'
    GROUP BY user_id, song_id
)
SELECT COALESCE(h.user_id,w.user_id) AS user_id,
       COALESCE(h.song_id,w.song_id) AS song_id,
       COALESCE(h.song_plays,0)+COALESCE(w.plays,0) AS song_plays
FROM songs_history h
FULL OUTER JOIN weekly_plays w
ON h.user_id=w.user_id AND h.song_id=w.song_id;

-- 18. Monthly Active Users
SELECT 7 AS month,
       COUNT(DISTINCT july.user_id) AS monthly_active_users
FROM user_actions july
JOIN user_actions june
ON july.user_id=june.user_id
WHERE EXTRACT(MONTH FROM july.event_date)=7
  AND EXTRACT(MONTH FROM june.event_date)=6
  AND EXTRACT(YEAR FROM july.event_date)=2022
  AND EXTRACT(YEAR FROM june.event_date)=2022;

-- 19. Shopping Spree
WITH transaction_ranks AS (
    SELECT user_id,
           DATE(transaction_date) AS transaction_date,
           ROW_NUMBER() OVER(
               PARTITION BY user_id
               ORDER BY DATE(transaction_date)
           ) AS rn
    FROM transactions
),
grouped_dates AS (
    SELECT user_id,
           transaction_date,
           transaction_date - rn * INTERVAL '1 day' AS grp
    FROM transaction_ranks
)
SELECT DISTINCT user_id
FROM grouped_dates
GROUP BY user_id, grp
HAVING COUNT(*) >= 3
ORDER BY user_id;
