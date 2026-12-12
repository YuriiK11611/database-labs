-- =====================================================================
-- Лабораторна робота №2 — Завдання 2 | Варіант 74 (БД itunes_db)
-- Точні 5 запитів з методички «Завдання 2 до лабор №2 MySQL.pdf»
-- Виділяй по одному блоку (разом із USE itunes_db;) і тисни Ctrl+Shift+Enter
-- =====================================================================

-- Запит 1 (Простий SELECT + фільтрація)
-- Умова: Вивести всі пісні певного жанру (Genre = 'Pop') або певного автора
-- (artist_id = 7), ціна яких менша за 10.
USE itunes_db;
SELECT DISTINCT s.id, s.title, g.genre_name, a.stage_name AS author, s.price
FROM songs s
JOIN genres g ON s.genre_id = g.id
JOIN song_authors sa ON s.id = sa.song_id
JOIN artists a ON sa.artist_id = a.id
WHERE (g.genre_name = 'Pop' OR sa.artist_id = 7)
  AND s.price < 10;


-- Запит 2 (Агрегатні функції: SUM, AVG)
-- Умова: Порахувати загальну кількість скачувань пісень за певний жанр
-- та середню ціну пісень у цьому жанрі.
USE itunes_db;
SELECT g.genre_name,
       SUM(s.downloads_count) AS total_downloads,
       ROUND(AVG(s.price), 2) AS avg_price
FROM songs s
JOIN genres g ON s.genre_id = g.id
WHERE g.genre_name = 'Rock'
GROUP BY g.genre_name;


-- Запит 3 (GROUP BY + HAVING)
-- Умова: Вивести список музичних лейблів із кількістю пісень,
-- які були скачані більш ніж 10 разів.
USE itunes_db;
SELECT ml.label_name,
       COUNT(s.id) AS popular_songs_count,
       SUM(s.downloads_count) AS total_downloads
FROM music_labels ml
JOIN albums al ON ml.id = al.label_id
JOIN songs s ON al.id = s.album_id
WHERE s.downloads_count > 10
GROUP BY ml.id, ml.label_name
HAVING COUNT(s.id) >= 1
ORDER BY popular_songs_count DESC, total_downloads DESC;


-- Запит 4 (JOIN кількох таблиць)
-- Умова: Вивести список користувачів та пісень, які вони скачали,
-- разом із назвою альбому та ім'ям виконавця.
USE itunes_db;
SELECT u.full_name AS user_name,
       s.title AS song_title,
       al.title AS album_title,
       ar.stage_name AS artist_name,
       ud.downloaded_at
FROM user_downloads ud
JOIN users u ON ud.user_id = u.id
JOIN songs s ON ud.song_id = s.id
JOIN albums al ON s.album_id = al.id
JOIN artists ar ON al.primary_artist_id = ar.id
ORDER BY u.full_name, ud.downloaded_at;


-- Запит 5 (Складний запит: JOIN + вкладений підзапит)
-- Умова: Вивести користувачів, які скачали пісні з альбому,
-- який має найбільшу кількість скачувань серед усіх альбомів.
USE itunes_db;
SELECT DISTINCT u.id, u.username, u.full_name, al.title AS top_album, s.title AS downloaded_song
FROM users u
JOIN user_downloads ud ON u.id = ud.user_id
JOIN songs s ON ud.song_id = s.id
JOIN albums al ON s.album_id = al.id
WHERE al.id = (
    SELECT s2.album_id
    FROM songs s2
    GROUP BY s2.album_id
    ORDER BY SUM(s2.downloads_count) DESC
    LIMIT 1
);
