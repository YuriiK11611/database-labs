-- =====================================================================
-- Демонстраційні виклики до лабораторної роботи №5 (MySQL Workbench)
-- =====================================================================
USE itunes_db;

-- Перелік створених процедур, функцій і тригерів
SELECT ROUTINE_TYPE, ROUTINE_NAME
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'itunes_db'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

SELECT TRIGGER_NAME, EVENT_MANIPULATION AS event, ACTION_TIMING AS timing, EVENT_OBJECT_TABLE AS tbl
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'itunes_db'
ORDER BY TRIGGER_NAME;

-- 1. Перевірка тригера на playlists (успішно)
INSERT INTO playlists (name, user_id) VALUES ('Test list', 3);

-- 2. Параметризована вставка пісні
CALL sp_insert_song('Місто весни', 240, 1.49, 100, 1, 2);

-- 3. Зв'язування M:M за псевдонімом і назвою пісні
CALL sp_link_artist_song('Eminem', 'Numb');

-- 4. Пакетна вставка Noname1..Noname10
CALL sp_insert_nonames();

-- 5. Статистика через користувацьку функцію fn_song_stat
CALL sp_song_stats('price');
CALL sp_song_stats('downloads_count');

-- 6. Процедура з курсором (динамічне створення двох таблиць)
CALL sp_split_songs_cursor();

-- Перегляд створених таблиць і очищення
SELECT TABLE_NAME
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME REGEXP '^songs_[0-9]{8}_[0-9]{6}_[0-9]{6}_[12]$';
CALL sp_drop_split_tables();

-- 7. Перевірка журналу видалень пісень
SELECT * FROM songs_delete_log;
