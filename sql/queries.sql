-- Game Library System: ten read-only practice queries
-- Run sample-data.sql first, then execute Q01-Q10 one at a time.
-- All expected results assume the unmodified practice dataset.
USE game_library_test;

-- Q01. Browse all games and their genre strings.
-- Expected: 10 rows, ordered by game_id.
SELECT game_id, game_name, genre
FROM games
ORDER BY game_id;

-- Q02. View all collection records with user, game and platform names.
-- Expected: 10 rows. Entry 1 is Alex / Sky Quest / PC / Playing / 12.5 / 8.
SELECT
    le.entry_id,
    u.username,
    g.game_name,
    g.genre,
    p.platform_name,
    le.status,
    le.playtime_hours,
    le.rating
FROM library_entries AS le
JOIN users AS u ON u.user_id = le.user_id
JOIN game_platforms AS gp ON gp.game_platform_id = le.game_platform_id
JOIN games AS g ON g.game_id = gp.game_id
JOIN platforms AS p ON p.platform_id = gp.platform_id
ORDER BY le.entry_id;

-- Q03. View Alex's personal library. Change user_id to 2 for Bella or 3 for Chris.
-- Expected for Alex: 5 rows; Sky Quest appears on PC and Nintendo Switch.
SELECT
    g.game_name,
    p.platform_name,
    le.status,
    le.playtime_hours,
    le.rating
FROM library_entries AS le
JOIN game_platforms AS gp ON gp.game_platform_id = le.game_platform_id
JOIN games AS g ON g.game_id = gp.game_id
JOIN platforms AS p ON p.platform_id = gp.platform_id
WHERE le.user_id = 1
ORDER BY le.entry_id;

-- Q04. Search for games whose genre text contains RPG.
-- Expected: Sky Quest and Castle Echo (2 rows).
-- LIKE is substring matching; these controlled sample names have no JRPG category.
SELECT game_id, game_name, genre
FROM games
WHERE genre LIKE '%RPG%'
ORDER BY game_id;

-- Q05. Find games Alex has not started.
-- Expected: Sky Quest / Nintendo Switch and Puzzle Island / PC (2 rows).
SELECT g.game_name, p.platform_name, le.status
FROM library_entries AS le
JOIN game_platforms AS gp ON gp.game_platform_id = le.game_platform_id
JOIN games AS g ON g.game_id = gp.game_id
JOIN platforms AS p ON p.platform_id = gp.platform_id
WHERE le.user_id = 1
  AND le.status = 'Not Started'
ORDER BY le.entry_id;

-- Q06. Count collection entries on each platform, across all users.
-- Expected: PC 5; PlayStation 5 1; Xbox Series X/S 1; Nintendo Switch 3.
-- COUNT(le.entry_id) avoids counting an uncollected catalog version.
SELECT p.platform_name, COUNT(le.entry_id) AS library_entries_count
FROM platforms AS p
LEFT JOIN game_platforms AS gp ON gp.platform_id = p.platform_id
LEFT JOIN library_entries AS le ON le.game_platform_id = gp.game_platform_id
GROUP BY p.platform_id, p.platform_name
ORDER BY p.platform_id;

-- Q07. Summarize each user's collection and total playing time, including empty users.
-- Expected: Alex 5 versions / 4 games / 35.5 hours;
--           Bella 5 versions / 5 games / 59.5 hours;
--           Chris 0 versions / 0 games / 0 hours.
SELECT
    u.username,
    COUNT(le.entry_id) AS collected_versions,
    COUNT(DISTINCT gp.game_id) AS different_games,
    COALESCE(SUM(le.playtime_hours), 0) AS total_hours
FROM users AS u
LEFT JOIN library_entries AS le ON le.user_id = u.user_id
LEFT JOIN game_platforms AS gp ON gp.game_platform_id = le.game_platform_id
GROUP BY u.user_id, u.username
ORDER BY u.user_id;

-- Q08. Calculate each user's completion rate by collection entry.
-- Expected: Alex 1/5 = 20.0%; Bella 2/5 = 40.0%; Chris 0/0 displays 0%.
-- NULLIF prevents division by zero; COALESCE displays 0 for an empty library.
SELECT
    u.username,
    COUNT(le.entry_id) AS total_entries,
    SUM(CASE WHEN le.status = 'Completed' THEN 1 ELSE 0 END) AS completed_entries,
    COALESCE(
        ROUND(
            100.0 * SUM(CASE WHEN le.status = 'Completed' THEN 1 ELSE 0 END)
            / NULLIF(COUNT(le.entry_id), 0),
            1
        ),
        0
    ) AS completion_rate_percent
FROM users AS u
LEFT JOIN library_entries AS le ON le.user_id = u.user_id
GROUP BY u.user_id, u.username
ORDER BY u.user_id;

-- Q09. List rated game-platform versions with average rating and rating count.
-- Expected: 5 rows. Neon Racer / PC is first (9.0, 1 rating).
-- Sky Quest / PC averages (8 + 9) / 2 = 8.5, with 2 ratings.
-- This is a small practice ranking; no minimum rating count is imposed.
SELECT
    g.game_name,
    p.platform_name,
    ROUND(AVG(le.rating), 1) AS average_rating,
    COUNT(le.rating) AS number_of_ratings
FROM game_platforms AS gp
JOIN games AS g ON g.game_id = gp.game_id
JOIN platforms AS p ON p.platform_id = gp.platform_id
JOIN library_entries AS le ON le.game_platform_id = gp.game_platform_id
WHERE le.rating IS NOT NULL
GROUP BY gp.game_platform_id, g.game_name, p.platform_name
ORDER BY average_rating DESC, gp.game_platform_id;

-- Q10. Find games that nobody has collected on any platform.
-- Expected: Arena Clash and Mystery House (2 rows).
SELECT g.game_id, g.game_name, g.genre
FROM games AS g
WHERE NOT EXISTS (
    SELECT 1
    FROM game_platforms AS gp
    JOIN library_entries AS le ON le.game_platform_id = gp.game_platform_id
    WHERE gp.game_id = g.game_id
)
ORDER BY g.game_id;
