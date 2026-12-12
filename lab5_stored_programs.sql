-- =====================================================================
-- Лабораторна робота №5 | Варіант 74: iTunes (itunes_db)
-- Збережувані програми MySQL: таблиці playlists і songs_delete_log,
-- 8 тригерів, 6 процедур, 1 користувацька функція
-- Запускається після data.sql (повторюваний сценарій)
-- =====================================================================

USE itunes_db;

-- ---------------------------------------------------------------------
-- 1. Видалення наявних об'єктів (для багаторазового запуску без помилок)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_playlists_bi;
DROP TRIGGER IF EXISTS trg_playlists_bu;
DROP TRIGGER IF EXISTS trg_users_bu_user_id;
DROP TRIGGER IF EXISTS trg_users_bd_playlists;
DROP TRIGGER IF EXISTS trg_genres_bd_deny;
DROP TRIGGER IF EXISTS trg_songs_ad_log;
DROP TRIGGER IF EXISTS trg_users_bi_username;
DROP TRIGGER IF EXISTS trg_users_bu_username;

DROP PROCEDURE IF EXISTS sp_insert_song;
DROP PROCEDURE IF EXISTS sp_link_artist_song;
DROP PROCEDURE IF EXISTS sp_insert_nonames;
DROP PROCEDURE IF EXISTS sp_song_stats;
DROP PROCEDURE IF EXISTS sp_split_songs_cursor;
DROP PROCEDURE IF EXISTS sp_drop_split_tables;
DROP FUNCTION  IF EXISTS fn_song_stat;

DROP TABLE IF EXISTS playlists;
DROP TABLE IF EXISTS songs_delete_log;

-- ---------------------------------------------------------------------
-- 2. Нові таблиці (playlists без FK + журнал songs_delete_log)
-- ---------------------------------------------------------------------
CREATE TABLE playlists (
    playlist_id INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    user_id     INT          NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_playlists_user (user_id)
) ENGINE = INNODB;

CREATE TABLE songs_delete_log (
    log_id     INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    song_id    INT          NOT NULL,
    title      VARCHAR(150) NOT NULL,
    price      DECIMAL(5,2) NOT NULL,
    deleted_at DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    deleted_by VARCHAR(100) NOT NULL
) ENGINE = INNODB;

DELIMITER $$

-- ---------------------------------------------------------------------
-- 3. Тригери цілісності зв'язку users 1:M playlists (замість FOREIGN KEY)
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_playlists_bi
BEFORE INSERT ON playlists
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = NEW.user_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'playlists.user_id: user does not exist';
    END IF;
END$$

CREATE TRIGGER trg_playlists_bu
BEFORE UPDATE ON playlists
FOR EACH ROW
BEGIN
    IF NEW.user_id <> OLD.user_id
       AND NOT EXISTS (SELECT 1 FROM users WHERE user_id = NEW.user_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'playlists.user_id: user does not exist';
    END IF;
END$$

CREATE TRIGGER trg_users_bu_user_id
BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
    IF NEW.user_id <> OLD.user_id
       AND EXISTS (SELECT 1 FROM playlists WHERE user_id = OLD.user_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'users.user_id cannot be changed: user has playlists';
    END IF;
END$$

CREATE TRIGGER trg_users_bd_playlists
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    DELETE FROM playlists WHERE user_id = OLD.user_id;
END$$

-- ---------------------------------------------------------------------
-- 4. Три довільні тригери (завдання 3: 3c, 3f, 3a)
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_genres_bd_deny
BEFORE DELETE ON genres
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Deleting rows from genres is forbidden';
END$$

CREATE TRIGGER trg_songs_ad_log
AFTER DELETE ON songs
FOR EACH ROW
BEGIN
    INSERT INTO songs_delete_log (song_id, title, price, deleted_at, deleted_by)
    VALUES (OLD.song_id, OLD.title, OLD.price, NOW(6), CURRENT_USER());
END$$

CREATE TRIGGER trg_users_bi_username
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    IF RIGHT(NEW.username, 2) = '00' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'username must not end with two zeros';
    END IF;
END$$

CREATE TRIGGER trg_users_bu_username
BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
    IF RIGHT(NEW.username, 2) = '00' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'username must not end with two zeros';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- 5. Збережені процедури та користувацька функція
-- ---------------------------------------------------------------------

-- (a) Параметризована вставка в таблицю songs
CREATE PROCEDURE sp_insert_song(
    IN p_title            VARCHAR(150),
    IN p_duration_seconds INT,
    IN p_price            DECIMAL(5,2),
    IN p_downloads_count  INT,
    IN p_album_id         INT,
    IN p_genre_id         INT
)
BEGIN
    IF p_title IS NULL OR TRIM(p_title) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Song title must not be empty';
    END IF;
    IF p_price IS NULL OR p_price <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Song price must be positive';
    END IF;

    INSERT INTO songs (title, duration_seconds, price, downloads_count, album_id, genre_id)
    VALUES (p_title, p_duration_seconds, p_price, COALESCE(p_downloads_count, 0), p_album_id, p_genre_id);

    SELECT song_id, title, duration_seconds, price, downloads_count, album_id, genre_id
    FROM songs
    WHERE song_id = LAST_INSERT_ID();
END$$

-- (b) Вставка у стикувальну таблицю artist_song за реальними значеннями
CREATE PROCEDURE sp_link_artist_song(
    IN p_pseudonym  VARCHAR(100),
    IN p_song_title VARCHAR(150)
)
BEGIN
    DECLARE v_artist_cnt INT DEFAULT 0;
    DECLARE v_song_cnt   INT DEFAULT 0;
    DECLARE v_artist_id  INT;
    DECLARE v_song_id    INT;

    SELECT COUNT(*), MIN(artist_id) INTO v_artist_cnt, v_artist_id
    FROM artists WHERE pseudonym = p_pseudonym;

    SELECT COUNT(*), MIN(song_id) INTO v_song_cnt, v_song_id
    FROM songs WHERE title = p_song_title;

    IF v_artist_cnt = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Artist with this pseudonym does not exist';
    ELSEIF v_artist_cnt > 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Several artists have this pseudonym';
    END IF;

    IF v_song_cnt = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Song with this title does not exist';
    ELSEIF v_song_cnt > 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Several songs have this title';
    END IF;

    IF EXISTS (SELECT 1 FROM artist_song
               WHERE artist_id = v_artist_id AND song_id = v_song_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This artist is already linked to this song';
    END IF;

    INSERT INTO artist_song (artist_id, song_id) VALUES (v_artist_id, v_song_id);

    SELECT a.artist_id, a.pseudonym, s.song_id, s.title AS song_title
    FROM artists a
    JOIN artist_song x ON x.artist_id = a.artist_id
    JOIN songs s       ON s.song_id   = x.song_id
    WHERE a.artist_id = v_artist_id AND s.song_id = v_song_id;
END$$

-- (c) Пакетна вставка 10 рядків Noname+№ у таблицю artists
CREATE PROCEDURE sp_insert_nonames()
BEGIN
    DECLARE v_start INT;
    DECLARE v_i     INT DEFAULT 0;

    SELECT COALESCE(MAX(CAST(SUBSTRING(pseudonym, 7) AS UNSIGNED)), 0) + 1
      INTO v_start
    FROM artists
    WHERE pseudonym REGEXP '^Noname[0-9]+$';

    WHILE v_i < 10 DO
        INSERT INTO artists (pseudonym) VALUES (CONCAT('Noname', v_start + v_i));
        SET v_i = v_i + 1;
    END WHILE;

    SELECT artist_id, pseudonym
    FROM artists
    WHERE pseudonym REGEXP '^Noname[0-9]+$'
      AND CAST(SUBSTRING(pseudonym, 7) AS UNSIGNED) >= v_start
    ORDER BY artist_id;
END$$

-- (d) Користувацька функція Max/Min/Sum/Avg та процедура виклику у SELECT
CREATE FUNCTION fn_song_stat(p_column VARCHAR(30), p_func VARCHAR(3))
RETURNS DECIMAL(14,2)
READS SQL DATA
BEGIN
    DECLARE v_res DECIMAL(14,2);

    SET p_column = LOWER(p_column);
    SET p_func   = UPPER(p_func);

    IF p_column NOT IN ('price', 'duration_seconds', 'downloads_count') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unsupported column';
    END IF;
    IF p_func NOT IN ('MAX', 'MIN', 'SUM', 'AVG') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unsupported function';
    END IF;

    IF p_column = 'price' THEN
        SELECT CASE p_func WHEN 'MAX' THEN MAX(price) WHEN 'MIN' THEN MIN(price)
                           WHEN 'SUM' THEN SUM(price) ELSE AVG(price) END
          INTO v_res FROM songs;
    ELSEIF p_column = 'duration_seconds' THEN
        SELECT CASE p_func WHEN 'MAX' THEN MAX(duration_seconds) WHEN 'MIN' THEN MIN(duration_seconds)
                           WHEN 'SUM' THEN SUM(duration_seconds) ELSE AVG(duration_seconds) END
          INTO v_res FROM songs;
    ELSE
        SELECT CASE p_func WHEN 'MAX' THEN MAX(downloads_count) WHEN 'MIN' THEN MIN(downloads_count)
                           WHEN 'SUM' THEN SUM(downloads_count) ELSE AVG(downloads_count) END
          INTO v_res FROM songs;
    END IF;

    RETURN v_res;
END$$

CREATE PROCEDURE sp_song_stats(IN p_column VARCHAR(30))
BEGIN
    SELECT p_column                       AS column_name,
           fn_song_stat(p_column, 'MAX')  AS max_value,
           fn_song_stat(p_column, 'MIN')  AS min_value,
           fn_song_stat(p_column, 'SUM')  AS sum_value,
           fn_song_stat(p_column, 'AVG')  AS avg_value;
END$$

-- (e) Процедура з курсором: динамічне створення 2 таблиць і випадковий розподіл рядків
CREATE PROCEDURE sp_split_songs_cursor()
BEGIN
    DECLARE v_done    INT DEFAULT 0;
    DECLARE v_song_id INT;
    DECLARE v_stamp   VARCHAR(30);
    DECLARE v_t1      VARCHAR(64);
    DECLARE v_t2      VARCHAR(64);
    DECLARE v_cnt1    INT DEFAULT 0;
    DECLARE v_cnt2    INT DEFAULT 0;

    DECLARE cur_songs CURSOR FOR SELECT song_id FROM songs ORDER BY song_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    SET v_stamp = DATE_FORMAT(NOW(6), '%Y%m%d_%H%i%s_%f');
    SET v_t1 = CONCAT('songs_', v_stamp, '_1');
    SET v_t2 = CONCAT('songs_', v_stamp, '_2');

    SET @sql_ddl = CONCAT('CREATE TABLE `', v_t1, '` LIKE songs');
    PREPARE stmt_ddl FROM @sql_ddl;
    EXECUTE stmt_ddl;
    DEALLOCATE PREPARE stmt_ddl;

    SET @sql_ddl = CONCAT('CREATE TABLE `', v_t2, '` LIKE songs');
    PREPARE stmt_ddl FROM @sql_ddl;
    EXECUTE stmt_ddl;
    DEALLOCATE PREPARE stmt_ddl;

    SET @sql_ins1 = CONCAT('INSERT INTO `', v_t1, '` SELECT * FROM songs WHERE song_id = ?');
    SET @sql_ins2 = CONCAT('INSERT INTO `', v_t2, '` SELECT * FROM songs WHERE song_id = ?');
    PREPARE stmt_ins1 FROM @sql_ins1;
    PREPARE stmt_ins2 FROM @sql_ins2;

    OPEN cur_songs;
    read_loop: LOOP
        FETCH cur_songs INTO v_song_id;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET @row_id = v_song_id;
        IF RAND() < 0.5 THEN
            EXECUTE stmt_ins1 USING @row_id;
            SET v_cnt1 = v_cnt1 + 1;
        ELSE
            EXECUTE stmt_ins2 USING @row_id;
            SET v_cnt2 = v_cnt2 + 1;
        END IF;
    END LOOP;
    CLOSE cur_songs;

    DEALLOCATE PREPARE stmt_ins1;
    DEALLOCATE PREPARE stmt_ins2;

    SELECT v_t1 AS table_1, v_cnt1 AS rows_in_table_1,
           v_t2 AS table_2, v_cnt2 AS rows_in_table_2;
END$$

CREATE PROCEDURE sp_drop_split_tables()
BEGIN
    DECLARE v_done    INT DEFAULT 0;
    DECLARE v_name    VARCHAR(64);
    DECLARE v_dropped INT DEFAULT 0;

    DECLARE cur_tables CURSOR FOR
        SELECT TABLE_NAME FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME REGEXP '^songs_[0-9]{8}_[0-9]{6}_[0-9]{6}_[12]$';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_tables;
    drop_loop: LOOP
        FETCH cur_tables INTO v_name;
        IF v_done = 1 THEN
            LEAVE drop_loop;
        END IF;
        SET @sql_drop = CONCAT('DROP TABLE `', v_name, '`');
        PREPARE stmt_drop FROM @sql_drop;
        EXECUTE stmt_drop;
        DEALLOCATE PREPARE stmt_drop;
        SET v_dropped = v_dropped + 1;
    END LOOP;
    CLOSE cur_tables;

    SELECT v_dropped AS dropped_tables;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- 6. Початкові тестові дані для таблиці playlists (11 записів)
-- ---------------------------------------------------------------------
INSERT INTO playlists (name, user_id) VALUES
('Favorites',      1),
('Workout Mix',    1),
('Road Trip',      2),
('Chill Evening',  3),
('Ukrainian Rock', 4),
('Synthwave 80s',  5),
('Focus & Study',  6),
('Top Hits',       7),
('Morning Coffee', 8),
('Night Drive',    9),
('Classic Rock',   10);
