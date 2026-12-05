CREATE DATABASE game_library_test
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_as_cs;

USE game_library_test;
-- user:

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,

    CONSTRAINT ck_username CHECK (
        CHAR_LENGTH(TRIM(username))>0 AND CHAR_LENGTH(username) = CHAR_LENGTH(trim(username)) -- Check username

    )
) ENGINE = InnoDB;


-- Games：
CREATE TABLE games (
    game_id INT AUTO_INCREMENT PRIMARY KEY,
    game_name VARCHAR(150) NOT NULL,
    genre VARCHAR(150) NOT NULL,
    Description TEXT NOT NULL,

    CONSTRAINT ck_game_name CHECK (
        CHAR_LENGTH(TRIM(game_name)) > 0 AND CHAR_LENGTH(game_name) = CHAR_LENGTH(TRIM(game_name))
    ),

    CONSTRAINT ck_genre CHECK (
        CHAR_LENGTH(TRIM(genre)) > 0 AND CHAR_LENGTH(genre) = CHAR_LENGTH(TRIM(genre))
    )
) ENGINE = InnoDB;


-- Platforms

CREATE TABLE platforms (
    platform_id INT AUTO_INCREMENT PRIMARY KEY,
    platform_name VARCHAR(50) NOT NULL UNIQUE,

    CONSTRAINT ck_platform_name CHECK (
        CHAR_LENGTH(TRIM(platform_name)) > 0 AND CHAR_LENGTH(platform_name) = CHAR_LENGTH(TRIM(platform_name))
    )
) ENGINE = InnoDB;


-- Game and platform versions: 
CREATE TABLE game_platforms (
    game_platform_id INT AUTO_INCREMENT PRIMARY KEY,
    game_id INT NOT NULL,
    platform_id INT NOT NULL,

    CONSTRAINT uq_game_platform
        UNIQUE (game_id, platform_id),

    CONSTRAINT fk_gp_game
        FOREIGN KEY (game_id)
        REFERENCES games (game_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,


    CONSTRAINT fk_gp_platform
        FOREIGN KEY (platform_id)
        REFERENCES platforms (platform_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT

) ENGINE = InnoDB;


-- Personal library entries
CREATE TABLE library_entries (
    entry_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    game_platform_id INT NOT NULL,

    rating INT DEFAULT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Not Started',
    playtime_hours DECIMAL(8,1) NOT NULL DEFAULT 0.0,

    CONSTRAINT uq_user_game_platform
        UNIQUE (user_id, game_platform_id),

    CONSTRAINT fk_le_user
        FOREIGN KEY (user_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_le_game_platform
        FOREIGN KEY (game_platform_id)
        REFERENCES game_platforms (game_platform_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,


    CONSTRAINT ck_le_rating CHECK (
        rating IS NULL OR rating BETWEEN 1 AND 10
    ),


    CONSTRAINT ck_status CHECK ( -- limit status only can be those 4 status
        status IN ( 
            'Not Started',
            'Playing',
            'Completed',
            'Dropped'
        )

    ),

    CONSTRAINT ck_le_playtime CHECK (
        playtime_hours >= 0
    ),

    CONSTRAINT ck_le_not_started CHECK (
        status <> 'Not Started'
        OR (playtime_hours = 0 AND rating IS NULL)
    )

) ENGINE = InnoDB;




