#1 Compute the average engagement rate per media type (e.g. photo, video, reel).
SELECT
    media_type,
    ROUND(AVG(engagement_rate),1) AS avg_engagement_rate
FROM instagram
GROUP BY media_type;
#2 Which post had the highest number of likes? Show its post_id, media_type, and likes.
SELECT
    post_id,
    media_type,
    likes
FROM instagram
ORDER BY likes DESC
LIMIT 1;
#3 Which media type (photo/video/...) has, on average, the highest reach per impression
#ratio?
SELECT
    media_type,
    AVG(reach / impressions) AS avg_reach_impression_ratio
FROM instagram
GROUP BY media_type
ORDER BY avg_reach_impression_ratio DESC
LIMIT 1;
#4 For posts that have more than 1000 impressions, what is the average number of
#comments?
SELECT
    ROUND(AVG(comments), 1) AS avg_comments
FROM instagram
WHERE impressions > 1000;
#5 Find the top 5 posts with the highest “comments-to-likes” ratio.
SELECT
    post_id,
    comments,
    likes,
    ROUND(comments / likes, 0) AS comments_to_likes_ratio
FROM  instagram
ORDER BY comments_to_likes_ratio DESC
LIMIT 5;
#6 For each media type, compute the total number of saves.
SELECT
    media_type,
    SUM(saves) AS total_saves
FROM instagram
GROUP BY media_type;
#7 What is the average number of shares per post for posts whose engagement_rate is
#above the dataset’s overall average engagement_rate?
SELECT
    ROUND(AVG(shares),1) AS avg_shares_above_avg_engagement
FROM instagram
WHERE engagement_rate >
      (SELECT AVG(engagement_rate) FROM instagram);
 #8      Count how many posts have zero shares but at least 1 like.
 SELECT
    COUNT(*) AS zero_shares_with_likes
FROM instagram
WHERE shares = 0
  AND likes >= 1;
#9 For each media type, find the post with maximum reach. Return post_id, reach,
#media_type.

SELECT 
    i.post_id,
    i.media_type,
    i.reach
FROM instagram i
JOIN (
    SELECT 
        media_type,
        MAX(reach) AS max_reach
    FROM instagram
    GROUP BY media_type
) m
ON i.media_type = m.media_type
AND i.reach = m.max_reach;
#10 Find the correlation (or at least compare) between likes and saves: for posts with
#above-median likes, compute average saves vs for posts with below-median likes.
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (ORDER BY likes) AS rn,
           COUNT(*) OVER() AS total_count
    FROM instagram
),
median_calc AS (
    SELECT likes AS median_likes
    FROM ranked
    WHERE rn = FLOOR((total_count+1)/2)  -- median for odd count
       OR rn = CEIL((total_count+1)/2)   -- also works for even count
)
SELECT
    CASE WHEN i.likes >= m.median_likes THEN 'Above Median'
         ELSE 'Below Median' END AS likes_group,
    AVG(i.saves) AS avg_saves
FROM instagram i
CROSS JOIN median_calc m
GROUP BY likes_group;

#11 What is the average impressions per post per media type?
SELECT 
    media_type,
    ROUND(AVG(impressions),1) AS avg_impressions
FROM instagram
GROUP BY media_type;

#12 Identify posts where engagement_rate is in the top 10% — list post_id, media_type,
#likes, comments, engagement_rate.

WITH ranked AS (
    SELECT 
        post_id,
        media_type,
        likes,
        comments,
        engagement_rate,
        PERCENT_RANK() OVER (ORDER BY engagement_rate DESC) AS pr
    FROM instagram
)
SELECT 
    post_id,
    media_type,
    likes,
    comments,
    engagement_rate
FROM ranked
WHERE pr <= 0.10
ORDER BY engagement_rate DESC;

#13 Among posts with more than 5000 reach, find the average likes for each media type.
SELECT 
    media_type,
    ROUND(AVG(likes), 0) AS avg_likes
FROM instagram
WHERE reach > 5000
GROUP BY media_type;
#14 For each media type, compute the ratio of total comments to total posts (i.e. average
#comments  per post).

SELECT 
    media_type,
    ROUND(SUM(comments) / COUNT(*), 2) AS avg_comments_per_post
FROM instagram
GROUP BY media_type;

#15 Find posts where (shares + saves + comments) is above the average of that sum across
#all posts . list those post_id and the sum.

SELECT 
    post_id,
    (shares + saves + comments) AS total_engagement
FROM instagram
WHERE (shares + saves + comments) > (
    SELECT AVG(shares + saves + comments)
    FROM instagram
)
ORDER BY total_engagement DESC;









