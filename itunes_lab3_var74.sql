-- =====================================================================
-- Лабораторна робота №3 | Варіант 74: iTunes
-- Сценарій реалізації БД у MySQL (багаторазовий запуск, 3NF, 11 таблиць,
-- 6 додаткових індексів, 10-15 записів у кожній таблиці — всього 135)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS itunes_lab3
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE itunes_lab3;

-- ---------------------------------------------------------------------
-- 1. Видалення існуючих таблиць (від залежних до батьківських)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS song_reviews;
DROP TABLE IF EXISTS user_downloads;
DROP TABLE IF EXISTS song_authors;
DROP TABLE IF EXISTS songs;
DROP TABLE IF EXISTS albums;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS artists;
DROP TABLE IF EXISTS music_labels;
DROP TABLE IF EXISTS subscription_plans;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS countries;

-- ---------------------------------------------------------------------
-- 2. Створення таблиць (від незалежних до залежних)
-- ---------------------------------------------------------------------
CREATE TABLE countries (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(80) NOT NULL,
    iso_code     CHAR(2)     NOT NULL,
    CONSTRAINT uq_countries_name UNIQUE (country_name),
    CONSTRAINT uq_countries_iso  UNIQUE (iso_code)
) ENGINE = InnoDB;

CREATE TABLE genres (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    genre_name  VARCHAR(60)  NOT NULL,
    description VARCHAR(255) NULL,
    CONSTRAINT uq_genres_name UNIQUE (genre_name)
) ENGINE = InnoDB;

CREATE TABLE subscription_plans (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    plan_name     VARCHAR(60)   NOT NULL,
    monthly_fee   DECIMAL(6,2)  NOT NULL,
    max_devices   TINYINT       NOT NULL,
    audio_quality VARCHAR(40)   NOT NULL,
    CONSTRAINT uq_plans_name UNIQUE (plan_name)
) ENGINE = InnoDB;

CREATE TABLE music_labels (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    label_name   VARCHAR(120) NOT NULL,
    founded_year SMALLINT     NULL,
    website      VARCHAR(150) NULL,
    country_id   INT          NOT NULL,
    CONSTRAINT uq_labels_name UNIQUE (label_name),
    CONSTRAINT fk_labels_country FOREIGN KEY (country_id)
        REFERENCES countries (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE artists (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    stage_name VARCHAR(120) NOT NULL,
    real_name  VARCHAR(120) NULL,
    debut_year SMALLINT     NULL,
    country_id INT          NOT NULL,
    label_id   INT          NULL,
    CONSTRAINT fk_artists_country FOREIGN KEY (country_id)
        REFERENCES countries (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_artists_label FOREIGN KEY (label_id)
        REFERENCES music_labels (id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE albums (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    title             VARCHAR(150) NOT NULL,
    release_date      DATE         NOT NULL,
    album_type        VARCHAR(20)  NOT NULL DEFAULT 'Album',
    upc_code          VARCHAR(30)  NOT NULL,
    label_id          INT          NOT NULL,
    primary_artist_id INT          NOT NULL,
    CONSTRAINT uq_albums_upc UNIQUE (upc_code),
    CONSTRAINT fk_albums_label FOREIGN KEY (label_id)
        REFERENCES music_labels (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_albums_artist FOREIGN KEY (primary_artist_id)
        REFERENCES artists (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE songs (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    title           VARCHAR(150)  NOT NULL,
    isrc_code       VARCHAR(20)   NOT NULL,
    duration_sec    SMALLINT      NOT NULL,
    price           DECIMAL(6,2)  NOT NULL,
    downloads_count INT           NOT NULL DEFAULT 0,
    release_date    DATE          NOT NULL,
    album_id        INT           NOT NULL,
    genre_id        INT           NOT NULL,
    CONSTRAINT uq_songs_isrc UNIQUE (isrc_code),
    CONSTRAINT fk_songs_album FOREIGN KEY (album_id)
        REFERENCES albums (id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_songs_genre FOREIGN KEY (genre_id)
        REFERENCES genres (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE song_authors (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    song_id     INT         NOT NULL,
    artist_id   INT         NOT NULL,
    author_role VARCHAR(30) NOT NULL,
    CONSTRAINT uq_song_authors UNIQUE (song_id, artist_id, author_role),
    CONSTRAINT fk_authors_song FOREIGN KEY (song_id)
        REFERENCES songs (id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_authors_artist FOREIGN KEY (artist_id)
        REFERENCES artists (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL,
    email         VARCHAR(120) NOT NULL,
    full_name     VARCHAR(120) NOT NULL,
    registered_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    country_id    INT          NOT NULL,
    plan_id       INT          NOT NULL,
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email    UNIQUE (email),
    CONSTRAINT fk_users_country FOREIGN KEY (country_id)
        REFERENCES countries (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_users_plan FOREIGN KEY (plan_id)
        REFERENCES subscription_plans (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE user_downloads (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    user_id       INT          NOT NULL,
    song_id       INT          NOT NULL,
    downloaded_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    price_paid    DECIMAL(6,2) NOT NULL,
    device_type   VARCHAR(40)  NOT NULL,
    audio_format  VARCHAR(20)  NOT NULL,
    CONSTRAINT uq_downloads_user_song UNIQUE (user_id, song_id),
    CONSTRAINT fk_downloads_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_downloads_song FOREIGN KEY (song_id)
        REFERENCES songs (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE song_reviews (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT          NOT NULL,
    song_id     INT          NOT NULL,
    rating      TINYINT      NOT NULL,
    review_text VARCHAR(500) NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_reviews_user_song UNIQUE (user_id, song_id),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_reviews_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_reviews_song FOREIGN KEY (song_id)
        REFERENCES songs (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 3. Додаткові індекси (6 індексів)
-- ---------------------------------------------------------------------
CREATE INDEX idx_songs_price           ON songs (price);
CREATE INDEX idx_songs_downloads_count ON songs (downloads_count);
CREATE INDEX idx_downloads_date        ON user_downloads (downloaded_at);
CREATE INDEX idx_albums_release_date   ON albums (release_date);
CREATE INDEX idx_artists_stage_name    ON artists (stage_name);
CREATE INDEX idx_reviews_song_rating   ON song_reviews (song_id, rating);

-- ---------------------------------------------------------------------
-- 4. Наповнення таблиць тестовими даними (10-15 записів, всього 135)
-- ---------------------------------------------------------------------

-- 4.1. countries (12 записів)
INSERT INTO countries (id, country_name, iso_code) VALUES
 (1,  'Ukraine',        'UA'),
 (2,  'United States',  'US'),
 (3,  'United Kingdom', 'GB'),
 (4,  'Germany',        'DE'),
 (5,  'France',         'FR'),
 (6,  'Canada',         'CA'),
 (7,  'Sweden',         'SE'),
 (8,  'Poland',         'PL'),
 (9,  'Japan',          'JP'),
 (10, 'Australia',      'AU'),
 (11, 'Italy',          'IT'),
 (12, 'Spain',          'ES');

-- 4.2. genres (10 записів)
INSERT INTO genres (id, genre_name, description) VALUES
 (1,  'Pop',         'Популярна мейнстримна музика'),
 (2,  'Rock',        'Рок та альтернативний рок'),
 (3,  'Hip-Hop',     'Хіп-хоп та реп-композиції'),
 (4,  'Electronic',  'Електронна та танцювальна музика'),
 (5,  'Indie',       'Незалежна альтернативна сцена'),
 (6,  'R&B',         'Ритм-енд-блюз та соул'),
 (7,  'Synthwave',   'Ретро-електроніка та синтвейв'),
 (8,  'Soundtrack',  'Музика до кінофільмів та ігор'),
 (9,  'Jazz',        'Джаз та інструментальна музика'),
 (10, 'Metal',       'Важкий рок та метал');

-- 4.3. subscription_plans (10 записів)
INSERT INTO subscription_plans (id, plan_name, monthly_fee, max_devices, audio_quality) VALUES
 (1,  'Free',          0.00,  1,  'Standard 128 kbps'),
 (2,  'Basic',         2.99,  1,  'Standard 256 kbps'),
 (3,  'Student',       5.99,  2,  'High 256 kbps'),
 (4,  'Individual',    10.99, 3,  'High 256 kbps'),
 (5,  'Duo',           14.99, 4,  'High 256 kbps'),
 (6,  'Family',        16.99, 6,  'High 256 kbps'),
 (7,  'Premium',       12.99, 5,  'Lossless 24-bit/48 kHz'),
 (8,  'Premium Plus',  19.99, 8,  'Hi-Res Lossless 24-bit/192 kHz'),
 (9,  'Annual',        9.25,  3,  'High 256 kbps'),
 (10, 'Corporate',     24.99, 10, 'Lossless 24-bit/48 kHz');

-- 4.4. music_labels (10 записів)
INSERT INTO music_labels (id, label_name, founded_year, website, country_id) VALUES
 (1,  'Universal Music Group',    1934, 'https://www.universalmusic.com', 2),
 (2,  'Sony Music Entertainment', 1929, 'https://www.sonymusic.com',      2),
 (3,  'Warner Music Group',       1958, 'https://www.wmg.com',            2),
 (4,  'Parlophone Records',       1896, 'https://www.parlophone.co.uk',   3),
 (5,  'ENKO Music',               2020, 'https://enko.com.ua',            1),
 (6,  'Best Music UA',            2016, 'https://bestmusic.com.ua',       1),
 (7,  'Ed Banger Records',        2003, 'https://edbangerrecords.com',    5),
 (8,  'Nuclear Blast',            1987, 'https://www.nuclearblast.com',   4),
 (9,  'Avex Trax',                1990, 'https://avex.jp',                9),
 (10, 'Modular Recordings',       1998, 'https://modularpeople.com',      10);

-- 4.5. artists (12 записів)
INSERT INTO artists (id, stage_name, real_name, debut_year, country_id, label_id) VALUES
 (1,  'The Weeknd',       'Abel Makkonen Tesfaye',            2010, 6,  1),
 (2,  'Coldplay',         'Coldplay Band',                    1997, 3,  4),
 (3,  'Daft Punk',        'Thomas Bangalter & Guy-Manuel',    1993, 5,  2),
 (4,  'Океан Ельзи',      'Святослав Вакарчук та гурт',       1994, 1,  6),
 (5,  'Kalush Orchestra', 'Олег Псюк та колектив',            2021, 1,  5),
 (6,  'Linkin Park',      'Linkin Park Band',                 1996, 2,  3),
 (7,  'Billie Eilish',    'Billie Eilish Baird O''Connell',   2015, 2,  1),
 (8,  'Rammstein',        'Rammstein Band',                   1994, 4,  1),
 (9,  'Tame Impala',      'Kevin Parker',                     2007, 10, 10),
 (10, 'Maneskin',         'Damiano David & Band',             2016, 11, 2),
 (11, 'Kenshi Yonezu',    'Kenshi Yonezu',                    2009, 9,  9),
 (12, 'Avicii',           'Tim Bergling',                     2006, 7,  1);

-- 4.6. albums (12 записів)
INSERT INTO albums (id, title, release_date, album_type, upc_code, label_id, primary_artist_id) VALUES
 (1,  'After Hours',                '2020-03-20', 'Album',  '602508818370', 1,  1),
 (2,  'A Rush of Blood to the Head','2002-08-26', 'Album',  '724354050428', 4,  2),
 (3,  'Random Access Memories',     '2013-05-17', 'Album',  '888837168625', 2,  3),
 (4,  'Суперсиметрія',              '2003-03-01', 'Album',  '482001123456', 6,  4),
 (5,  'Stefania',                   '2022-02-07', 'Single', '482009988776', 5,  5),
 (6,  'Meteora',                    '2003-03-25', 'Album',  '093624818625', 3,  6),
 (7,  'Happier Than Ever',          '2021-07-30', 'Album',  '602435973517', 1,  7),
 (8,  'Mutter',                     '2001-04-02', 'Album',  '731454963923', 8,  8),
 (9,  'Currents',                   '2015-07-17', 'Album',  '602547306777', 10, 9),
 (10, 'RUSH!',                      '2023-01-20', 'Album',  '196587478926', 2,  10),
 (11, 'Stray Sheep',                '2020-08-05', 'Album',  '454736645790', 9,  11),
 (12, 'True',                       '2013-09-13', 'Album',  '602537484607', 1,  12);

-- 4.7. songs (15 записів)
INSERT INTO songs (id, title, isrc_code, duration_sec, price, downloads_count, release_date, album_id, genre_id) VALUES
 (1,  'Blinding Lights',    'USUG11904206', 200, 1.29, 154200, '2019-11-29', 1,  7),
 (2,  'Save Your Tears',    'USUG12000658', 215, 1.29, 118500, '2020-03-20', 1,  1),
 (3,  'Clocks',             'GBAYE0200771', 307, 0.99,  94300, '2002-08-26', 2,  2),
 (4,  'The Scientist',      'GBAYE0200772', 309, 0.99, 102400, '2002-08-26', 2,  2),
 (5,  'Instant Crush',      'USQX91300105', 337, 1.29,  87650, '2013-05-17', 3,  4),
 (6,  'Кішка',              'UAAB10300012', 231, 0.79,  43200, '2003-03-01', 4,  2),
 (7,  'Stefania',           'UAEN12200001', 179, 0.99,  76800, '2022-02-07', 5,  3),
 (8,  'Numb',               'USWB10300474', 187, 1.29, 189400, '2003-03-25', 6,  2),
 (9,  'Happier Than Ever',  'USUM72105936', 298, 1.29,  98700, '2021-07-30', 7,  5),
 (10, 'Sonne',              'DEUM70100025', 272, 1.19, 112300, '2001-02-12', 8,  10),
 (11, 'The Less I Know',    'AUUM71500303', 216, 1.29,  91400, '2015-07-17', 9,  5),
 (12, 'Gossip',             'ITB002201410', 168, 1.19,  64500, '2023-01-13', 10, 2),
 (13, 'Lemon',              'JPU901800431', 255, 1.29,  83900, '2018-02-12', 11, 1),
 (14, 'Wake Me Up',         'SEUM71301326', 247, 1.29, 142800, '2013-06-17', 12, 4),
 (15, 'Summer Pulse',       'SEUM71301399', 204, 0.99,  51200, '2013-05-01', 12, 4);

-- 4.8. song_authors (15 записів)
INSERT INTO song_authors (id, song_id, artist_id, author_role) VALUES
 (1,  1,  1,  'Vocals'),
 (2,  1,  1,  'Composer'),
 (3,  2,  1,  'Vocals'),
 (4,  3,  2,  'Vocals'),
 (5,  4,  2,  'Composer'),
 (6,  5,  3,  'Producer'),
 (7,  6,  4,  'Vocals'),
 (8,  7,  5,  'Vocals'),
 (9,  8,  6,  'Vocals'),
 (10, 9,  7,  'Vocals'),
 (11, 10, 8,  'Vocals'),
 (12, 11, 9,  'Producer'),
 (13, 12, 10, 'Vocals'),
 (14, 13, 11, 'Composer'),
 (15, 14, 12, 'Producer');

-- 4.9. users (12 записів)
INSERT INTO users (id, username, email, full_name, registered_at, country_id, plan_id) VALUES
 (1,  'ykuleba',  'yurii.kuleba@example.com',    'Юрій Кулеба',      '2025-09-12 10:15:00', 1,  3),
 (2,  'okoval',   'olena.koval@example.com',     'Олена Коваль',     '2025-10-03 14:22:00', 1,  4),
 (3,  'mboyko',   'maksym.boyko@example.com',    'Максим Бойко',     '2025-11-18 19:40:00', 1,  3),
 (4,  'jsmith',   'john.smith@example.com',      'John Smith',       '2024-06-21 08:05:00', 2,  6),
 (5,  'ebrown',   'emily.brown@example.com',     'Emily Brown',      '2024-08-14 16:50:00', 3,  4),
 (6,  'lweber',   'lukas.weber@example.com',     'Lukas Weber',      '2025-01-27 11:30:00', 4,  7),
 (7,  'knowak',   'katarzyna.nowak@example.com', 'Katarzyna Nowak',  '2025-04-09 20:10:00', 8,  1),
 (8,  'cdupont',  'claire.dupont@example.com',   'Claire Dupont',    '2025-07-19 13:45:00', 5,  4),
 (9,  'hsato',    'haruto.sato@example.com',     'Haruto Sato',      '2025-02-11 09:20:00', 9,  8),
 (10, 'mrossi',   'marco.rossi@example.com',     'Marco Rossi',      '2025-05-04 17:35:00', 11, 5),
 (11, 'elind',    'erik.lindqvist@example.com',  'Erik Lindqvist',   '2025-06-15 12:00:00', 7,  9),
 (12, 'agarcia',  'ana.garcia@example.com',      'Ana Garcia',       '2025-08-28 21:10:00', 12, 2);

-- 4.10. user_downloads (15 записів)
INSERT INTO user_downloads (id, user_id, song_id, downloaded_at, price_paid, device_type, audio_format) VALUES
 (1,  1,  1,  '2026-01-10 18:20:00', 1.29, 'iPhone 17',     'ALAC'),
 (2,  1,  8,  '2026-01-12 21:05:00', 1.29, 'iPhone 17',     'ALAC'),
 (3,  2,  6,  '2026-01-15 09:30:00', 0.79, 'MacBook Air',   'AAC 256'),
 (4,  2,  7,  '2026-01-18 12:14:00', 0.99, 'iPhone 16',     'ALAC'),
 (5,  3,  10, '2026-02-01 22:45:00', 1.19, 'Windows PC',    'AAC 256'),
 (6,  4,  2,  '2026-02-04 07:55:00', 1.29, 'iPhone 15 Pro', 'ALAC'),
 (7,  5,  3,  '2026-02-11 15:10:00', 0.99, 'iPad Pro',      'ALAC'),
 (8,  6,  5,  '2026-02-14 17:40:00', 1.29, 'MacBook Pro',   'Hi-Res ALAC'),
 (9,  7,  9,  '2026-02-20 11:02:00', 1.29, 'iPhone 15',     'AAC 256'),
 (10, 8,  4,  '2026-02-25 19:18:00', 0.99, 'iPhone 16 Pro', 'ALAC'),
 (11, 9,  13, '2026-03-02 08:30:00', 1.29, 'iPhone 16',     'Hi-Res ALAC'),
 (12, 10, 12, '2026-03-05 16:45:00', 1.19, 'MacBook Air',   'ALAC'),
 (13, 11, 14, '2026-03-09 20:10:00', 1.29, 'iPhone 17',     'AAC 256'),
 (14, 11, 15, '2026-03-10 21:00:00', 0.89, 'iPhone 17',     'AAC 256'),
 (15, 12, 11, '2026-03-14 14:25:00', 1.29, 'iPad Air',      'ALAC');

-- 4.11. song_reviews (12 записів)
INSERT INTO song_reviews (id, user_id, song_id, rating, review_text, created_at) VALUES
 (1,  1,  1,  5, 'Класний синтвейв-трек, чудово звучить у Lossless.',    '2026-01-11 10:00:00'),
 (2,  1,  8,  5, 'Класика, яку хочеться переслуховувати постійно.',       '2026-01-13 12:30:00'),
 (3,  2,  6,  5, 'Улюблена пісня з альбому Суперсиметрія.',               '2026-01-16 14:15:00'),
 (4,  3,  10, 4, 'Потужне звучання та якісний мастеринг.',                '2026-02-02 18:45:00'),
 (5,  4,  2,  5, 'Дуже атмосферна композиція.',                           '2026-02-05 09:20:00'),
 (6,  5,  3,  5, 'Неймовірна фортепіанна партія.',                        '2026-02-12 16:00:00'),
 (7,  6,  5,  5, 'Один із найкращих треків Daft Punk.',                   '2026-02-15 20:10:00'),
 (8,  8,  4,  4, 'Спокійна мелодійна пісня для вечора.',                  '2026-02-26 21:05:00'),
 (9,  9,  13, 5, 'Сильний вокал і красиве аранжування.',                  '2026-03-03 11:40:00'),
 (10, 10, 12, 4, 'Енергійний гітарний риф.',                              '2026-03-06 19:00:00'),
 (11, 11, 14, 5, 'Легендарний танцювальний хіт.',                         '2026-03-10 09:15:00'),
 (12, 12, 11, 5, 'Чудова басова лінія та стильний продакшн.',             '2026-03-15 15:30:00');

-- ---------------------------------------------------------------------
-- 5. Перевірка кількості записів та індексів
-- ---------------------------------------------------------------------
SELECT 'countries'          AS table_name, COUNT(*) AS rows_count FROM countries
UNION ALL SELECT 'genres',             COUNT(*) FROM genres
UNION ALL SELECT 'subscription_plans', COUNT(*) FROM subscription_plans
UNION ALL SELECT 'music_labels',       COUNT(*) FROM music_labels
UNION ALL SELECT 'artists',            COUNT(*) FROM artists
UNION ALL SELECT 'albums',             COUNT(*) FROM albums
UNION ALL SELECT 'songs',              COUNT(*) FROM songs
UNION ALL SELECT 'song_authors',       COUNT(*) FROM song_authors
UNION ALL SELECT 'users',              COUNT(*) FROM users
UNION ALL SELECT 'user_downloads',     COUNT(*) FROM user_downloads
UNION ALL SELECT 'song_reviews',       COUNT(*) FROM song_reviews;

SHOW INDEX FROM songs;
