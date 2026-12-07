/* =====================================================================
   SOCIAL MEDIA (IG CLONE) — STUDENT ANSWER TEMPLATE
   ===================================================================== */

USE ig_clone;


/* =====================================================================
   OBJECTIVE QUESTIONS
   ===================================================================== */

-- O1
-- Are there any tables with duplicate or missing null values? If so, how
-- would you handle them?

-- Checking Null values  or Missing values from all the given tables:
Select * from users
where id is null or username is null or created_at is null;

Select * from tags
where id is null or tag_name is null or created_at is null;

Select * from photos
where id is null or image_url is null or user_id  is null or created_dat  is null;

Select * from photo_tags
where photo_id is null or tag_id is null;

Select * from likes
where user_id is null or photo_id is null or created_at is null;

Select * from follows
where follower_id is null or followee_id is null or created_at is null;

Select * from comments
where id is null or comment_text is null or user_id is null or photo_id is null or created_at is null;

-- Checking Dulplicate values from the given tables:
Select id, username,created_at, count(*) from users
group by id, username,created_at 
having count(*)>1;

Select id,tag_name,created_at, count(*) from tags
group by id,tag_name,created_at
having count(*)>1;

Select id , image_url , count(*)  from photos 
group by id , image_url  
having count(*)>1;

Select photo_id, tag_id,count(*) from photo_tags
group by photo_id, tag_id 
having count(*)>1;

Select user_id, photo_id, created_at, count(*)  from likes 
group by user_id, photo_id, created_at 
having count(*)>1;

Select follower_id, followee_id , created_at, count(*) from follows
group by follower_id, followee_id, created_at 
having count(*)>1;

Select *, count(*) from comments
group by  id, comment_text, user_id, photo_id, created_at 
having count(*)>1;

-- O2
-- What is the distribution of user activity levels (e.g., number of posts,
-- likes, comments) across the user base?

Select u.id, u.username, 
count(distinct p.id) as total_posts,
count(distinct l.photo_id) as total_likes_given,
count(distinct c.id) as total_comments_made 
from users u
inner join photos p on u.id=p.user_id
inner join likes l on u.id=l.user_id
inner join comments c on u.id=c.user_id
group by u.id, u.username
order by u.id;


-- O3
-- Calculate the average number of tags per post (photo_tags and photos
-- tables).

Select p.id, round(count(pt.tag_id)/count(distinct p.id),2) as Average_tags
from photo_tags pt 
right join photos p on pt.photo_id=p.id
group by p.id
order by p.id asc;


-- O4
-- Identify the top users with the highest engagement rates (likes, comments)
-- on their posts and rank them.

With CTE1 as 
(Select u.id as user_id, count(distinct c.id) as total_comments,
count(distinct l.photo_id) as total_likes
from users u 
join comments c on u.id=c.user_id
join likes l on u.id=l.user_id
join photos p on l.user_id=p.user_id
group by u.id),
CTE2 as 
(Select u.id as user_id, count(distinct p.id) as total_posts
from users u 
join photos p on u.id=p.user_id 
group by u.id)
Select C1.user_id as user_id,round((C1.total_comments+C1.total_likes)/C2.total_posts,2) as engagement_rates,
rank() over (order by round((C1.total_comments+C1.total_likes)/C2.total_posts,2) desc)  as rnk
from CTE1 C1 
join CTE2 C2 on C1.user_id=C2.user_id;


-- O5
-- Which users have the highest number of followers and followings?

With followers_data as 
(Select u.id, count(f1.follower_id) as total_follower
from users u 
join follows f1 on u.id=f1.followee_id
group by u.id),
following_data as 
(Select u.id, count(f2.followee_id) as total_following
from users u 
join follows f2 on u.id=f2.follower_id
group by u.id)

Select fd1.id as user_id, coalesce(total_following,0) as total_following, total_follower
from followers_data fd1
left join following_data fd2 on fd1.id=fd2.id;


-- O6
-- Calculate the average engagement rate (likes, comments) per post for each
-- user.

With total_engagement_data as 
(Select p.user_id, p.id as post_id, 
count(distinct l.photo_id) as total_likes, 
count(distinct c.id) as total_comments,
(count(distinct l.photo_id)+count(distinct c.id)) as total_engagement
from photos p
left join likes l on p.id=l.photo_id
left join comments c on p.id=c.photo_id
group by p.user_id, p.id)
Select user_id, round(avg(total_engagement),2) as average_engagement_per_post
from total_engagement_data
group by user_id
order by average_engagement_per_post desc;

-- O7
-- Get the list of users who have never liked any post (users and likes
-- tables)

Select id as user_id
from users
where id not in(Select user_id from likes);

-- O8
-- How can you leverage user-generated content (posts, hashtags, photo tags)
-- to create more personalized and engaging ad campaigns?

-- Part 1
Select t.id, t.tag_name, count(distinct pt.photo_id) as No_of_posts
from photo_tags pt 
join tags t on pt.tag_id=t.id
group by t.id, t.tag_name
order by No_of_posts desc;

-- Part 2
Select pt.photo_id, count( distinct l.user_id) as NumberOfLikes, count(distinct c.id) as NumberOFComments  
from photo_tags pt 
join likes l on pt.photo_id = l.photo_id 
join comments c on c.photo_id = pt.photo_id 
group by pt.photo_id 
 order by NumberOFlikes desc, NumberOFcomments  desc  
 limit 5; 

-- O9
-- Are there any correlations between user activity levels and specific
-- content types (e.g., photos, videos, reels)? How can this information
-- guide content creation and curation strategies?

-- senerio 1
Select pt.photo_id, count(distinct pt.tag_id) as No_of_tags, count(distinct l.user_id) as No_of_likes,
count(distinct c.id) as No_of_comments
from photo_tags pt 
join likes l on pt.photo_id=l.photo_id
join comments c on pt.photo_id=c.photo_id
group by pt.photo_id
order by No_of_tags desc;

-- senerio 2
with cte1 as 
(Select u.id, p.id as Post_id , 
count(distinct  c.id) as No_of_comments,  
count( distinct l.photo_id) as No_of_likes ,  
count(distinct pt.tag_id) as No_of_tags 
from users u 
join comments c on u.id = c.user_id 
join likes l on u.id = l.user_id 
join photos p on u.id = p.user_id 
join photo_tags pt on pt.photo_id = l.photo_id
group by u.id, p.id),
cte2 as (Select u.id as user_id, count(distinct p.id) as No_of_posts 
from users u 
join photos p  on p.user_id = u.id
group by u.id) 
 
Select c1.id as user_id , round(sum((c1.No_of_comments+c1.No_of_likes)/c2.No_of_posts),2) as Avg_Engagement_rate ,
sum( c1.No_of_tags)as No_of_tags  
from cte1 c1 join cte2 c2 on c1.id = c2.user_id
group by user_id 
order by Avg_Engagement_rate desc;

-- O10
-- Calculate the total number of likes, comments, and photo tags for each
-- user.

With cte1 as 
(Select u.id as user_id, count(distinct l.photo_id) as total_likes,
count(distinct c.id) as total_comments
from users u 
join likes l on u.id=l.user_id
join comments c on u.id=c.user_id
group by u.id),

cte2 as (Select p1.user_id, p1.id as photo_id, Q.total_tags 
  from photos p1 join 
 (Select p.id as Photo_id , count(distinct ph.tag_id) as total_tags 
 from photos p 
 join photo_tags ph on p.id = ph.photo_id
group by p.id) as Q on Q.photo_id = p1.id)

Select c1.user_id, c1.total_comments, c1.total_likes, sum(c2.total_tags) as total_tags 
from cte1 c1 
join cte2 c2 on c1.user_id = c2.user_id
group by c1.user_id;

-- O11
-- Rank users based on their total engagement (likes, comments, shares) over a
-- month.

With cte1 as
(Select u.id as user_id, coalesce(month(c.created_at),"N/A") as Month, 
count(distinct c.id) as total_comments, 
count(distinct l.photo_id) as total_likes 
from users u
left join comments c on u.id = c.user_id 
left join likes l on u.id = l.user_id 
left join photos pt on pt.user_id = l.photo_id 
 group by u.id,month)
 Select  distinct user_id , month , total_comments+total_likes as Total_engagements , 
 rank() over(order by total_comments+total_likes desc) as rnk 
 from cte1;

-- O12
-- Retrieve the hashtags that have been used in posts with the highest average
-- number of likes. Use a CTE to calculate the average likes for each
-- hashtag first.

with cte1 as 
(Select pt.tag_id , count(distinct pt.photo_id) as Per_post_count 
from photo_tags pt 
join likes l on pt.photo_id = l.photo_id 
group by pt.tag_id),

cte2 as (Select pt.tag_id, count(l.photo_id) as total_likes 
from photo_tags pt 
join likes l on pt.photo_id = l.photo_id
group by pt.tag_id)

Select c1.tag_id, round(c2.total_likes/c1.Per_post_count,2) as Avg_likes 
from cte1  c1 
join cte2 c2 on c1.tag_id = c2.tag_id 
order by c2.total_likes/c1.Per_post_count desc 
limit 1;

-- O13
-- Retrieve the users who have started following someone after being followed
-- by that person.

select  distinct f1.follower_id  
from follows f1 
join follows f2 on f1.created_at< f2.created_at;


/* =====================================================================
   SUBJECTIVE QUESTIONS
   ===================================================================== */

-- S1
-- Based on user engagement and activity levels, which users would you
-- consider the most loyal or valuable? How would you reward or incentivize
-- these users?

With cte1 as 
(Select u.id as user_id, count(distinct l.photo_id) as total_likes,
count(distinct c.id) as total_comments,
count(distinct p.id) as total_posts
from users u 
join likes l on u.id=l.user_id
join comments c on u.id=c.user_id
join photos p on u.id=p.user_id
group by u.id)
Select user_id, total_likes, total_comments, total_posts,
round((total_likes+total_comments)/total_posts,2) as total_engagements
from cte1
order by  total_engagements desc, total_posts desc, total_likes desc, total_comments desc;


-- S2
-- For inactive users, what strategies would you recommend to re-engage them
-- and encourage them to start posting or engaging again?

Select u.id as user_id
from users u
where u.id not in (Select l.user_id from likes l)
and u.id not in (Select c.user_id from comments c)
and u.id not in (Select p.user_id from photos p);

-- S3
-- Which hashtags or content topics have the highest engagement rates? How can
-- this information guide content strategy and ad campaigns?

With cte1 as (select p1.photo_id ,p1.tag_id, q.NumberOFComments, q2.numberOFLikes, q3.NumberOFPosts 
from photo_tags p1 
join (select c.photo_id, count(distinct c.id) as NumberOFComments from comments c 
group by  c.photo_id) as Q on Q.photo_id = p1.photo_id 
join (select l.photo_id, count(distinct l.user_id) as numberOFLikes from likes l
group by l.photo_id) as Q2 on Q2.photo_id = p1.photo_id 
join (select p.tag_id, count(distinct p.photo_id) as NumberOFPosts from photo_tags p
group by p.tag_id) as Q3 on Q3.tag_id = p1.tag_id),
cte2 as (select tag_id, sum(NumberOFComments) as Total_comments, sum(numberOFLikes)as Total_likes , NumberOfPosts as Total_posts 
from cte1 
group by tag_id)
select c2.tag_id,t.tag_name , round((c2.Total_likes+c2.total_comments)/c2.Total_posts,2) as Engagement_rate from cte2 c2 join tags t on  c2.tag_id = t.id
order by engagement_rate desc;

-- S4
-- Are there any patterns or trends in user engagement based on demographics
-- (age, location, gender) or posting times? How can these insights inform
-- targeted marketing campaigns?

Select * from users;
Select * from photos;

-- S5
-- Based on follower counts and engagement rates, which users would be ideal
-- candidates for influencer marketing campaigns? How would you approach
-- and collaborate with these influencers?

With cte1 as 
(Select u.id as user_id, count(distinct l.photo_id) as total_likes,
count(distinct c.id) as total_comments,
count(distinct p.id) as total_posts
from users u 
join likes l on u.id=l.user_id
join comments c on u.id=c.user_id
join photos p on u.id=p.user_id
group by u.id)

Select c1.user_id, Q.Followers as total_followers,
round((c1.total_likes+c1.total_comments)/c1.total_posts,2) as Engagement_rate
from cte1  c1 
join (select followee_id, count(distinct follower_id) as Followers from follows
group by followee_id) as Q on c1.user_id = Q.followee_id
 
order by engagement_rate desc, total_followers desc;

-- S6
-- Based on user behavior and engagement data, how would you segment the user
-- base for targeted marketing campaigns or personalized recommendations?



-- S7
-- If data on ad campaigns (impressions, clicks, conversions) is available,
-- how would you measure their effectiveness and optimize future campaigns?



-- S8
-- How can you use user activity data to identify potential brand ambassadors
-- or advocates who could help promote Instagram's initiatives or events?

Select u.id, u.username,
 count(distinct p.id) as NoOfPosts, 
count(distinct l.photo_id) as NoOFLikes, 
count(distinct c.id) as NoOfComments  
from comments c 
inner join photos p on c.user_id = p.user_id 
inner join likes l on l.user_id = p.user_id 
right join users u on u.id = p.user_id 
group by u.id, u.username  
order by NoOfPosts desc;


-- S9
-- How would you approach this problem, if the objective and subjective
-- questions weren't given?



-- S10
-- Assuming there's a "User_Interactions" table tracking user engagements, how
-- can you update the "Engagement_Type" column to change all instances of
-- "Like" to "Heart" to align with Instagram's terminology?



/* ===================================== END OF FILE ===================================== */
