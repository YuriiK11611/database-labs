-- =====================================================================
-- Лабораторна робота №1 | Варіант 74: iTunes
-- Проєктування реляційної БД (3NF, 11 таблиць, PK, UNIQUE, FK, 4 індекси)
-- =====================================================================

DROP DATABASE IF EXISTS itunes_db;
CREATE DATABASE itunes_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE itunes_db;

-- 1. Країни (довідник для усунення дублювання у лейблах, артистах і користувачах)
CREATE TABLE countries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(80) NOT NULL UNIQUE,
    iso_code CHAR(2) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 2. Музичні лейбли
CREATE TABLE music_labels (
    id INT AUTO_INCREMENT PRIMARY KEY,
    label_name VARCHAR(120) NOT NULL UNIQUE,
    founded_year SMALLINT NULL,
    website VARCHAR(150) NULL,
    country_id INT NOT NULL,
    CONSTRAINT fk_labels_country
        FOREIGN KEY (country_id) REFERENCES countries(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. Музичні жанри
CREATE TABLE genres (
    id INT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(60) NOT NULL UNIQUE,
    description VARCHAR(255) NULL
) ENGINE=InnoDB;

-- 4. Виконавці та автори
CREATE TABLE artists (
    id INT AUTO_INCREMENT PRIMARY KEY,
    stage_name VARCHAR(120) NOT NULL,
    real_name VARCHAR(120) NULL,
    debut_year SMALLINT NULL,
    country_id INT NOT NULL,
    label_id INT NULL,
    CONSTRAINT fk_artists_country
        FOREIGN KEY (country_id) REFERENCES countries(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_artists_label
        FOREIGN KEY (label_id) REFERENCES music_labels(id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 5. Альбоми
CREATE TABLE albums (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    release_date DATE NOT NULL,
    album_type VARCHAR(20) NOT NULL,
    upc_code VARCHAR(30) NOT NULL UNIQUE,
    label_id INT NOT NULL,
    primary_artist_id INT NOT NULL,
    CONSTRAINT fk_albums_label
        FOREIGN KEY (label_id) REFERENCES music_labels(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_albums_artist
        FOREIGN KEY (primary_artist_id) REFERENCES artists(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. Пісні
CREATE TABLE songs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    isrc_code VARCHAR(20) NOT NULL UNIQUE,
    duration_sec SMALLINT NOT NULL,
    price DECIMAL(6,2) NOT NULL,
    downloads_count INT NOT NULL DEFAULT 0,
    release_date DATE NOT NULL,
    album_id INT NOT NULL,
    genre_id INT NOT NULL,
    CONSTRAINT fk_songs_album
        FOREIGN KEY (album_id) REFERENCES albums(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_songs_genre
        FOREIGN KEY (genre_id) REFERENCES genres(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. Автори пісень (зв'язок M:N між піснями та виконавцями/авторами)
CREATE TABLE song_authors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    song_id INT NOT NULL,
    artist_id INT NOT NULL,
    author_role VARCHAR(30) NOT NULL,
    CONSTRAINT uq_song_author_role UNIQUE (song_id, artist_id, author_role),
    CONSTRAINT fk_sa_song
        FOREIGN KEY (song_id) REFERENCES songs(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_sa_artist
        FOREIGN KEY (artist_id) REFERENCES artists(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8. Тарифні плани сервісу
CREATE TABLE subscription_plans (
    id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(60) NOT NULL UNIQUE,
    monthly_fee DECIMAL(6,2) NOT NULL,
    max_devices TINYINT NOT NULL,
    audio_quality VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

-- 9. Профілі користувачів сервісу iTunes
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    registered_at DATETIME NOT NULL,
    country_id INT NOT NULL,
    plan_id INT NOT NULL,
    CONSTRAINT fk_users_country
        FOREIGN KEY (country_id) REFERENCES countries(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_users_plan
        FOREIGN KEY (plan_id) REFERENCES subscription_plans(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 10. Скачані користувачами пісні
CREATE TABLE user_downloads (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    song_id INT NOT NULL,
    downloaded_at DATETIME NOT NULL,
    price_paid DECIMAL(6,2) NOT NULL,
    device_type VARCHAR(40) NOT NULL,
    audio_format VARCHAR(20) NOT NULL,
    CONSTRAINT uq_user_song_download UNIQUE (user_id, song_id),
    CONSTRAINT fk_downloads_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_downloads_song
        FOREIGN KEY (song_id) REFERENCES songs(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 11. Відгуки та оцінки пісень від користувачів
CREATE TABLE song_reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    song_id INT NOT NULL,
    rating TINYINT NOT NULL,
    review_text VARCHAR(500) NULL,
    created_at DATETIME NOT NULL,
    CONSTRAINT uq_user_song_review UNIQUE (user_id, song_id),
    CONSTRAINT fk_reviews_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_reviews_song
        FOREIGN KEY (song_id) REFERENCES songs(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- Користувацькі індекси (мінімум 3 за умовою — створюємо 4)
-- =====================================================================
CREATE INDEX idx_songs_price ON songs(price);
CREATE INDEX idx_songs_downloads_count ON songs(downloads_count);
CREATE INDEX idx_downloads_date ON user_downloads(downloaded_at);
CREATE INDEX idx_albums_release_date ON albums(release_date);

-- =====================================================================
-- Наповнення таблиць тестовими даними (5-10 записів у кожній таблиці)
-- =====================================================================

INSERT INTO countries (country_name, iso_code) VALUES
('Ukraine', 'UA'),
('United States', 'US'),
('United Kingdom', 'GB'),
('Canada', 'CA'),
('Germany', 'DE'),
('France', 'FR'),
('Sweden', 'SE'),
('Poland', 'PL');

INSERT INTO music_labels (label_name, founded_year, website, country_id) VALUES
('Universal Music Group', 1934, 'https://www.universalmusic.com', 2),
('Sony Music Entertainment', 1929, 'https://www.sonymusic.com', 2),
('Warner Music Group', 1958, 'https://www.wmg.com', 2),
('Parlophone Records', 1896, 'https://www.parlophone.co.uk', 3),
('ENKO Music', 2020, 'https://enko.com.ua', 1),
('Best Music UA', 2016, 'https://bestmusic.com.ua', 1),
('Ed Banger Records', 2003, 'https://edbangerrecords.com', 6);

INSERT INTO genres (genre_name, description) VALUES
('Pop', 'Популярна мейнстримна музика'),
('Rock', 'Рок та альтернативний рок'),
('Hip-Hop', 'Хіп-хоп та реп-композиції'),
('Electronic', 'Електронна та танцювальна музика'),
('Indie', 'Незалежна альтернативна сцена'),
('R&B', 'Ритм-енд-блюз та соул'),
('Synthwave', 'Ретро-електроніка та синтвейв'),
('Soundtrack', 'Музика до кінофільмів та ігор');

INSERT INTO artists (stage_name, real_name, debut_year, country_id, label_id) VALUES
('The Weeknd', 'Abel Makkonen Tesfaye', 2010, 4, 1),
('Coldplay', 'Coldplay Band', 1997, 3, 4),
('Daft Punk', 'Thomas Bangalter & Guy-Manuel', 1993, 6, 2),
('Океан Ельзи', 'Святослав Вакарчук та гурт', 1994, 1, 6),
('Kalush Orchestra', 'Олег Псюк та колектив', 2021, 1, 5),
('Linkin Park', 'Linkin Park Band', 1996, 2, 3),
('Billie Eilish', 'Billie Eilish Pirate Baird O''Connell', 2015, 2, 1),
('Rammstein', 'Rammstein Band', 1994, 5, 1);

INSERT INTO albums (title, release_date, album_type, upc_code, label_id, primary_artist_id) VALUES
('After Hours', '2020-03-20', 'LP', '602508818370', 1, 1),
('A Rush of Blood to the Head', '2002-08-26', 'LP', '724354050428', 4, 2),
('Random Access Memories', '2013-05-17', 'LP', '888837168625', 2, 3),
('Суперсиметрія', '2003-03-01', 'LP', '482001123456', 6, 4),
('Stefania (Single)', '2022-02-07', 'Single', '482009988776', 5, 5),
('Meteora', '2003-03-25', 'LP', '093624818625', 3, 6),
('Happier Than Ever', '2021-07-30', 'LP', '602435973517', 1, 7),
('Mutter', '2001-04-02', 'LP', '731454963923', 1, 8);

INSERT INTO songs (title, isrc_code, duration_sec, price, downloads_count, release_date, album_id, genre_id) VALUES
('Blinding Lights', 'USUG11904206', 200, 1.29, 154200, '2019-11-29', 1, 7),
('Save Your Tears', 'USUG12000658', 215, 1.29, 118500, '2020-03-20', 1, 1),
('Clocks', 'GBAYE0200771', 307, 0.99, 94300, '2002-08-26', 2, 2),
('The Scientist', 'GBAYE0200772', 309, 0.99, 102400, '2002-08-26', 2, 2),
('Instant Crush', 'USQX91300105', 337, 1.29, 87650, '2013-05-17', 3, 4),
('Кішка', 'UAAB10300012', 231, 0.79, 43200, '2003-03-01', 4, 2),
('Stefania', 'UAEN12200001', 179, 0.99, 76800, '2022-02-07', 5, 3),
('Numb', 'USWB10300474', 187, 1.29, 189400, '2003-03-25', 6, 2),
('Happier Than Ever', 'USUM72105936', 298, 1.29, 98700, '2021-07-30', 7, 5),
('Sonne', 'DEUM70100025', 272, 1.19, 112300, '2001-02-12', 8, 2);

INSERT INTO song_authors (song_id, artist_id, author_role) VALUES
(1, 1, 'Vocals'),
(1, 1, 'Composer'),
(2, 1, 'Vocals'),
(3, 2, 'Vocals'),
(4, 2, 'Composer'),
(5, 3, 'Producer'),
(6, 4, 'Vocals'),
(7, 5, 'Vocals'),
(8, 6, 'Vocals'),
(9, 7, 'Vocals'),
(10, 8, 'Vocals');

INSERT INTO subscription_plans (plan_name, monthly_fee, max_devices, audio_quality) VALUES
('Free Store Account', 0.00, 2, 'AAC 256 kbps'),
('Student', 2.99, 3, 'Lossless ALAC'),
('Individual', 4.99, 5, 'Lossless ALAC'),
('Family', 7.99, 10, 'Hi-Res Lossless'),
('Premier Bundle', 14.99, 10, 'Spatial Audio + Hi-Res');

INSERT INTO users (username, email, full_name, registered_at, country_id, plan_id) VALUES
('ykuleba', 'yurii.kuleba@example.com', 'Юрій Кулеба', '2025-09-12 10:15:00', 1, 2),
('okoval', 'olena.koval@example.com', 'Олена Коваль', '2025-10-03 14:22:00', 1, 3),
('mboyko', 'maksym.boyko@example.com', 'Максим Бойко', '2025-11-18 19:40:00', 1, 2),
('jsmith', 'john.smith@example.com', 'John Smith', '2024-06-21 08:05:00', 2, 4),
('ebrown', 'emily.brown@example.com', 'Emily Brown', '2024-08-14 16:50:00', 3, 3),
('lweber', 'lukas.weber@example.com', 'Lukas Weber', '2025-01-27 11:30:00', 5, 5),
('knowak', 'katarzyna.nowak@example.com', 'Katarzyna Nowak', '2025-04-09 20:10:00', 8, 1),
('cdupont', 'claire.dupont@example.com', 'Claire Dupont', '2025-07-19 13:45:00', 6, 3);

INSERT INTO user_downloads (user_id, song_id, downloaded_at, price_paid, device_type, audio_format) VALUES
(1, 1, '2026-01-10 18:20:00', 1.29, 'iPhone 17', 'ALAC'),
(1, 8, '2026-01-12 21:05:00', 1.29, 'iPhone 17', 'ALAC'),
(2, 6, '2026-01-15 09:30:00', 0.79, 'MacBook Air', 'AAC 256'),
(2, 7, '2026-01-18 12:14:00', 0.99, 'iPhone 16', 'ALAC'),
(3, 10, '2026-02-01 22:45:00', 1.19, 'Windows PC', 'AAC 256'),
(4, 2, '2026-02-04 07:55:00', 1.29, 'iPhone 15 Pro', 'ALAC'),
(5, 3, '2026-02-11 15:10:00', 0.99, 'iPad Pro', 'ALAC'),
(6, 5, '2026-02-14 17:40:00', 1.29, 'MacBook Pro', 'Hi-Res ALAC'),
(7, 9, '2026-02-20 11:02:00', 1.29, 'iPhone 15', 'AAC 256'),
(8, 4, '2026-02-25 19:18:00', 0.99, 'iPhone 16 Pro', 'ALAC');

INSERT INTO song_reviews (user_id, song_id, rating, review_text, created_at) VALUES
(1, 1, 5, 'Класний синтвейв-трек, ідеально звучить у Lossless.', '2026-01-11 10:00:00'),
(1, 8, 5, 'Класика, яку хочеться переслуховувати постійно.', '2026-01-13 12:30:00'),
(2, 6, 5, 'Улюблена пісня з альбому Суперсиметрія.', '2026-01-16 14:15:00'),
(3, 10, 4, 'Потужне звучання, якісний мастеринг.', '2026-02-02 18:45:00'),
(4, 2, 5, 'Дуже атмосферна композиція.', '2026-02-05 09:20:00'),
(5, 3, 5, 'Неймовірна фортепіанна партія.', '2026-02-12 16:00:00'),
(6, 5, 5, 'Один із найкращих треків Daft Punk.', '2026-02-15 20:10:00'),
(8, 4, 4, 'Спокійна мелодійна пісня для вечора.', '2026-02-26 21:05:00');
