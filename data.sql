CREATE DATABASE IF NOT EXISTS itunes_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE itunes_db;

DROP TABLE IF EXISTS user_downloads;
DROP TABLE IF EXISTS artist_song;
DROP TABLE IF EXISTS songs;
DROP TABLE IF EXISTS albums;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS artists;
DROP TABLE IF EXISTS labels;
DROP TABLE IF EXISTS subscription_types;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS countries;

CREATE TABLE countries (
    country_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE genres (
    genre_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE subscription_types (
    sub_type_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    price_per_month DECIMAL(5,2) NOT NULL
) ENGINE = INNODB;

CREATE TABLE labels (
    label_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    founded_year INT NULL DEFAULT NULL,
    country_id INT NULL DEFAULT NULL
) ENGINE = INNODB;

CREATE TABLE artists (
    artist_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    pseudonym VARCHAR(100) NOT NULL,
    real_name VARCHAR(100) NULL DEFAULT NULL,
    country_id INT NULL DEFAULT NULL
) ENGINE = INNODB;

CREATE TABLE users (
    user_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    registration_date DATE NOT NULL,
    country_id INT NULL DEFAULT NULL,
    sub_type_id INT NULL DEFAULT NULL
) ENGINE = INNODB;

CREATE TABLE albums (
    album_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    release_date DATE NOT NULL,
    label_id INT NULL DEFAULT NULL
) ENGINE = INNODB;

CREATE TABLE songs (
    song_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    duration_seconds INT NOT NULL,
    price DECIMAL(5,2) NOT NULL,
    downloads_count INT NULL DEFAULT 0,
    album_id INT NULL DEFAULT NULL,
    genre_id INT NULL DEFAULT NULL
) ENGINE = INNODB;

CREATE TABLE artist_song (
    artist_id INT NOT NULL,
    song_id INT NOT NULL,
    PRIMARY KEY (artist_id, song_id)
) ENGINE = INNODB;

CREATE TABLE user_downloads (
    download_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    song_id INT NOT NULL,
    download_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    price_paid DECIMAL(5,2) NOT NULL
) ENGINE = INNODB;

ALTER TABLE labels
ADD CONSTRAINT FK_labels_countries
FOREIGN KEY (country_id) REFERENCES countries (country_id)
ON DELETE SET NULL;

ALTER TABLE artists
ADD CONSTRAINT FK_artists_countries
FOREIGN KEY (country_id) REFERENCES countries (country_id)
ON DELETE SET NULL;

ALTER TABLE users
ADD CONSTRAINT FK_users_countries
FOREIGN KEY (country_id) REFERENCES countries (country_id)
ON DELETE SET NULL,
ADD CONSTRAINT FK_users_subscription_types
FOREIGN KEY (sub_type_id) REFERENCES subscription_types (sub_type_id)
ON DELETE SET NULL;

ALTER TABLE albums
ADD CONSTRAINT FK_albums_labels
FOREIGN KEY (label_id) REFERENCES labels (label_id)
ON DELETE CASCADE;

ALTER TABLE songs
ADD CONSTRAINT FK_songs_albums
FOREIGN KEY (album_id) REFERENCES albums (album_id)
ON DELETE CASCADE,
ADD CONSTRAINT FK_songs_genres
FOREIGN KEY (genre_id) REFERENCES genres (genre_id)
ON DELETE SET NULL;

ALTER TABLE artist_song
ADD CONSTRAINT FK_artist_song_artists
FOREIGN KEY (artist_id) REFERENCES artists (artist_id)
ON DELETE CASCADE,
ADD CONSTRAINT FK_artist_song_songs
FOREIGN KEY (song_id) REFERENCES songs (song_id)
ON DELETE CASCADE;

ALTER TABLE user_downloads
ADD CONSTRAINT FK_user_downloads_users
FOREIGN KEY (user_id) REFERENCES users (user_id)
ON DELETE CASCADE,
ADD CONSTRAINT FK_user_downloads_songs
FOREIGN KEY (song_id) REFERENCES songs (song_id)
ON DELETE CASCADE;

CREATE INDEX idx_artist_pseudonym ON artists (pseudonym);
CREATE INDEX idx_song_title ON songs (title);
CREATE INDEX idx_download_date ON user_downloads (download_date);
CREATE INDEX idx_album_title ON albums (title);

INSERT INTO countries (country_id, name) VALUES
(1, 'Ukraine'),
(2, 'USA'),
(3, 'United Kingdom'),
(4, 'Canada'),
(5, 'Germany'),
(6, 'France'),
(7, 'Sweden'),
(8, 'South Korea'),
(9, 'Australia'),
(10, 'Japan'),
(11, 'Italy'),
(12, 'Poland');

INSERT INTO genres (genre_id, name) VALUES
(1, 'Pop'),
(2, 'Rock'),
(3, 'Hip-Hop'),
(4, 'Electronic'),
(5, 'R&B'),
(6, 'Indie Rock'),
(7, 'Alternative'),
(8, 'Metal'),
(9, 'Jazz'),
(10, 'Classical'),
(11, 'Synthwave'),
(12, 'Folk');

INSERT INTO subscription_types (sub_type_id, name, price_per_month) VALUES
(1, 'Free Trial', 0.00),
(2, 'Student', 2.99),
(3, 'Individual', 5.99),
(4, 'Duo', 7.99),
(5, 'Family', 9.99),
(6, 'Hi-Fi Lossless', 11.99),
(7, 'Annual Basic', 4.99),
(8, 'Annual Pro', 8.99),
(9, 'Artist Promo', 1.99),
(10, 'VIP Unlimited', 14.99);

INSERT INTO labels (label_id, name, founded_year, country_id) VALUES
(1, 'Universal Music Group', 1934, 2),
(2, 'Sony Music Entertainment', 1929, 2),
(3, 'Warner Music Group', 1958, 2),
(4, 'Susy Production', 2000, 1),
(5, 'Mozgi Entertainment', 2010, 1),
(6, 'XL Recordings', 1989, 3),
(7, 'Republic Records', 1995, 2),
(8, 'Interscope Records', 1990, 2),
(9, 'Parlophone', 1896, 3),
(10, 'Columbia Records', 1887, 2),
(11, 'Nuclear Blast', 1987, 5),
(12, 'Enko Music', 2020, 1);

INSERT INTO artists (artist_id, pseudonym, real_name, country_id) VALUES
(1, 'Океан Ельзи', 'Святослав Вакарчук', 1),
(2, 'The Weeknd', 'Abel Makkonen Tesfaye', 4),
(3, 'Imagine Dragons', 'Dan Reynolds', 2),
(4, 'Arctic Monkeys', 'Alex Turner', 3),
(5, 'Daft Punk', 'Thomas Bangalter', 6),
(6, 'Rammstein', 'Till Lindemann', 5),
(7, 'Kalush Orchestra', 'Олег Псюк', 1),
(8, 'Eminem', 'Marshall Bruce Mathers III', 2),
(9, 'Adele', 'Adele Laurie Blue Adkins', 3),
(10, 'The Hardkiss', 'Юлія Саніна', 1),
(11, 'Linkin Park', 'Mike Shinoda', 2),
(12, 'Maneskin', 'Damiano David', 11);

INSERT INTO users (user_id, username, email, registration_date, country_id, sub_type_id) VALUES
(1, 'yurii_dev', 'yurii.k@gmail.com', '2025-01-15', 1, 2),
(2, 'alex_music', 'alex.turner@ukr.net', '2025-02-10', 1, 3),
(3, 'maksym_lviv', 'maksym.lviv@gmail.com', '2025-03-05', 1, 5),
(4, 'john_doe', 'jdoe99@yahoo.com', '2025-03-20', 2, 6),
(5, 'anna_korol', 'anna.korol@gmail.com', '2025-04-12', 1, 2),
(6, 'oleh_tarasov', 'oleh.t@outlook.com', '2025-05-01', 12, 3),
(7, 'sarah_connor', 's.connor@gmail.com', '2025-06-18', 3, 4),
(8, 'dmytro_it', 'dmytro.code@gmail.com', '2025-07-22', 1, 6),
(9, 'kate_melnyk', 'k.melnyk@ukr.net', '2025-08-30', 1, 2),
(10, 'felix_berg', 'felix.berg@web.de', '2025-09-14', 5, 3),
(11, 'nazar_b', 'nazar.boyko@gmail.com', '2025-10-02', 1, 1),
(12, 'victoria_s', 'v.savchenko@gmail.com', '2025-11-11', 4, 10);

INSERT INTO albums (album_id, title, release_date, label_id) VALUES
(1, 'Земля', '2013-05-20', 4),
(2, 'After Hours', '2020-03-20', 7),
(3, 'Night Visions', '2012-09-04', 8),
(4, 'AM', '2013-09-09', 6),
(5, 'Random Access Memories', '2013-05-17', 10),
(6, 'Mutter', '2001-04-02', 1),
(7, 'Hotin', '2021-02-19', 12),
(8, 'The Eminem Show', '2002-05-26', 8),
(9, '21', '2011-01-24', 6),
(10, 'Залізна ластівка', '2018-09-19', 5),
(11, 'Meteora', '2003-03-25', 3),
(12, 'Teatro d''ira: Vol. I', '2021-03-19', 2);

INSERT INTO songs (song_id, title, duration_seconds, price, downloads_count, album_id, genre_id) VALUES
(1, 'Обійми', 224, 1.29, 1540, 1, 2),
(2, 'Blinding Lights', 200, 1.49, 5420, 2, 11),
(3, 'Radioactive', 186, 1.29, 3890, 3, 7),
(4, 'Do I Wanna Know?', 272, 1.29, 4100, 4, 6),
(5, 'Get Lucky', 248, 1.49, 3200, 5, 4),
(6, 'Sonne', 272, 1.29, 2850, 6, 8),
(7, 'Stefania', 183, 0.99, 6100, 7, 3),
(8, 'Without Me', 290, 1.29, 4300, 8, 3),
(9, 'Rolling in the Deep', 228, 1.29, 3950, 9, 1),
(10, 'Кораблі', 205, 0.99, 1980, 10, 7),
(11, 'Numb', 187, 1.49, 5120, 11, 2),
(12, 'Zitti e buoni', 194, 1.29, 2740, 12, 2);

INSERT INTO artist_song (artist_id, song_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10),
(11, 11),
(12, 12),
(1, 10),
(3, 11),
(2, 5);

INSERT INTO user_downloads (download_id, user_id, song_id, download_date, price_paid) VALUES
(1, 1, 1, '2026-01-10 14:20:00', 1.29),
(2, 1, 2, '2026-01-11 18:05:12', 1.49),
(3, 2, 4, '2026-01-15 09:30:45', 1.29),
(4, 3, 7, '2026-01-20 21:15:30', 0.99),
(5, 4, 11, '2026-02-01 11:00:00', 1.49),
(6, 5, 10, '2026-02-05 16:45:22', 0.99),
(7, 6, 6, '2026-02-12 20:10:05', 1.29),
(8, 7, 9, '2026-02-18 13:25:50', 1.29),
(9, 8, 3, '2026-03-01 10:12:19', 1.29),
(10, 9, 1, '2026-03-04 19:50:40', 1.29),
(11, 10, 5, '2026-03-10 08:40:10', 1.49),
(12, 11, 8, '2026-03-15 22:05:33', 1.29),
(13, 12, 12, '2026-03-20 15:33:27', 1.29),
(14, 1, 11, '2026-03-25 17:19:00', 1.49),
(15, 8, 2, '2026-03-28 12:00:00', 1.49);
