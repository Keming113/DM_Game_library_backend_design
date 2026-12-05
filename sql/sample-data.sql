-- Game Library System: small fictional practice dataset
-- Matches the user's current FIVE-table schema, including games.genre.
-- Run after schema.sql has created the tables.
-- Assumes all five tables are EMPTY. Run this file only once.
-- No DROP, DELETE, REPLACE or INSERT IGNORE statements are used.
-- All game titles, platform availability and player activity below are fictional.

USE game_library_test;

START TRANSACTION;

-- 1. Three sample users. Chris intentionally has no library entries.
INSERT INTO users (user_id, username) VALUES
    (1, 'Alex'),
    (2, 'Bella'),
    (3, 'Chris');

-- 2. Ten fictional games. Use a comma followed by a space between genres.
-- 2. Sample games
INSERT INTO games (game_id, game_name, genre, Description) VALUES
                                                               (1, 'Sky Quest', 'RPG, Adventure', 'Explore floating islands and complete quests.'),
                                                               (2, 'Neon Racer', 'Racing', 'Race through a city at night.'),
                                                               (3, 'Farm Valley', 'Simulation', 'Grow crops and care for farm animals.'),
                                                               (4, 'Castle Echo', 'RPG, Action', 'Explore a castle and battle its guardians.'),
                                                               (5, 'Puzzle Island', 'Puzzle', 'Solve puzzles to unlock paths across an island.'),
                                                               (6, 'Star Patrol', 'Action', 'Pilot a spaceship and defend a space station.'),
                                                               (7, 'Ocean Journey', 'Adventure', 'Sail between islands and discover hidden coves.'),
                                                               (8, 'City Builder', 'Simulation, Strategy', 'Plan roads and manage a growing city.'),
                                                               (9, 'Arena Clash', 'Action', 'Battle opponents in an arena.'),
                                                               (10, 'Mystery House', 'Puzzle, Adventure', 'Find clues and solve a mystery in an old house.');

-- 3. Sample platforms
INSERT INTO platforms (platform_id, platform_name) VALUES
                                                       (1, 'PC'),
                                                       (2, 'PlayStation 5'),
                                                       (3, 'Xbox Series X/S'),
                                                       (4, 'Nintendo Switch');



-- 4. Twelve game-platform versions for the ten games.
-- Sky Quest and Mystery House each have two platform versions.
INSERT INTO game_platforms (game_platform_id, game_id, platform_id) VALUES
    (1, 1, 1),
    (2, 1, 4),
    (3, 2, 1),
    (4, 3, 4),
    (5, 4, 2),
    (6, 5, 1),
    (7, 6, 3),
    (8, 7, 4),
    (9, 8, 1),
    (10, 9, 2),
    (11, 10, 1),
    (12, 10, 4);

-- 5. Ten personal library entries.
-- Alex collects Sky Quest on both PC and Switch.
-- Not Started always has zero hours and a NULL rating.
INSERT INTO library_entries
    (entry_id, user_id, game_platform_id, rating, status, playtime_hours)
VALUES
    (1, 1, 1, 8, 'Playing', 12.5),
    (2, 1, 2, NULL, 'Not Started', 0.0),
    (3, 1, 3, 9, 'Completed', 20.0),
    (4, 1, 4, 5, 'Dropped', 3.0),
    (5, 1, 6, NULL, 'Not Started', 0.0),
    (6, 2, 1, 9, 'Completed', 30.0),
    (7, 2, 5, 8, 'Playing', 8.0),
    (8, 2, 7, 7, 'Completed', 15.0),
    (9, 2, 8, NULL, 'Playing', 6.5),
    (10, 2, 9, NULL, 'Not Started', 0.0);

COMMIT;

-- Check the import. Expected row counts: 3, 10, 4, 12, 10.
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL
SELECT 'games', COUNT(*) FROM games
UNION ALL
SELECT 'platforms', COUNT(*) FROM platforms
UNION ALL
SELECT 'game_platforms', COUNT(*) FROM game_platforms
UNION ALL
SELECT 'library_entries', COUNT(*) FROM library_entries;

-- If an INSERT fails, stop executing the file and run ROLLBACK;
-- investigate the error before retrying. Do not continue through an error
-- to COMMIT. These fixed IDs are intended only for an empty practice dataset.
