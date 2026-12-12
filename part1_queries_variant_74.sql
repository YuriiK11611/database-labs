-- =====================================================================
-- SQL-запити для Варіанта 74 (MySQL Workbench)
-- Виконуй запити по черзі: виділи блок (разом із USE ...) і натисни Ctrl+Shift+Enter
-- або клікни на іконку блискавки з курсором (Execute statement under cursor).
-- =====================================================================

-- Завдання 1. БД «Комп'ютерна фірма»
-- Вивести моделі ПК із кількістю RAM більшою за 64 Мб (model, ram, price),
-- впорядкувати за зростанням за стовпцем hd.
USE computer_firm;
SELECT model, ram, price
FROM PC
WHERE ram > 64
ORDER BY hd ASC;


-- Завдання 2. БД «Фірма прийому вторинної сировини»
-- З таблиці Outcome вивести всю інформацію за березень місяць.
USE recycling_firm;
SELECT *
FROM Outcome
WHERE MONTH(date) = 3;


-- Завдання 3. БД «Комп'ютерна фірма»
-- Вивести усі можливі моделі ПК, їх виробників та ціну (якщо вона вказана): maker, model, price.
USE computer_firm;
SELECT p.maker, p.model, pc.price
FROM Product p
LEFT JOIN PC pc ON p.model = pc.model
WHERE p.type = 'PC';


-- Завдання 4. БД «Комп'ютерна фірма»
-- Знайти тих виробників ПК, усі моделі ПК яких є в наявності в таблиці PC
-- (вкладені підзапити та оператори IN, ALL, ANY). Вивести maker.
USE computer_firm;
SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND maker NOT IN (
      SELECT maker
      FROM Product
      WHERE type = 'PC'
        AND model <> ALL (SELECT model FROM PC)
  );


-- Завдання 5. БД «Комп'ютерна фірма»
-- Вивести тих виробників ноутбуків, які також випускають і принтери. Вивести maker.
USE computer_firm;
SELECT DISTINCT maker
FROM Product
WHERE type = 'Laptop'
  AND maker IN (
      SELECT maker
      FROM Product
      WHERE type = 'Printer'
  );


-- Завдання 6. БД «Аеропорт»
-- Вивести дані для таблиці Trip з об'єднаними значеннями town_from та town_to
-- у форматі 'from Rostov to Paris'.
USE airport_db;
SELECT trip_no, ID_comp, plane,
       CONCAT('from ', TRIM(town_from), ' to ', TRIM(town_to)) AS route,
       time_out, time_in
FROM Trip;


-- Завдання 7. БД «Комп'ютерна фірма»
-- Знайти ноутбуки, швидкість яких є меншою за швидкість будь-якого з ПК (type, model, speed).
USE computer_firm;
SELECT DISTINCT p.type, l.model, l.speed
FROM Laptop l
JOIN Product p ON l.model = p.model
WHERE l.speed < (SELECT MIN(speed) FROM PC);


-- Завдання 8. БД «Кораблі»
-- Вказати назву та країну кораблів, що були потоплені в битвах,
-- але лише для тих, для яких країна є відомою (ship, country).
USE ships_db;
SELECT ship, country
FROM (
    SELECT o.ship,
           COALESCE(
               (SELECT c.country
                FROM Ships s
                JOIN Classes c ON s.class = c.class
                WHERE s.name = o.ship),
               (SELECT c.country
                FROM Classes c
                WHERE c.class = o.ship)
           ) AS country
    FROM Outcomes o
    WHERE o.result = 'sunk'
) AS t
WHERE country IS NOT NULL;


-- Завдання 9. БД «Комп'ютерна фірма»
-- Для таблиці Product вивести maker, laptop ('yes(N)' або 'no').
USE computer_firm;
SELECT maker,
       CASE
           WHEN cnt > 0 THEN CONCAT('yes(', cnt, ')')
           ELSE 'no'
       END AS laptop
FROM (
    SELECT DISTINCT p.maker,
           (SELECT COUNT(*)
            FROM Laptop l
            JOIN Product p2 ON l.model = p2.model
            WHERE p2.maker = p.maker) AS cnt
    FROM Product p
) AS t
ORDER BY maker;


-- Завдання 10. БД «Кораблі»
-- Перерахувати назви головних кораблів, наявних у БД (врахувати Outcomes): назва корабля, class.
USE ships_db;
SELECT s.name AS ship_name, s.class
FROM Ships s
WHERE EXISTS (
    SELECT 1
    FROM Classes c
    WHERE c.class = s.name AND c.class = s.class
)
UNION
SELECT o.ship AS ship_name, o.ship AS class
FROM Outcomes o
WHERE EXISTS (
    SELECT 1
    FROM Classes c
    WHERE c.class = o.ship
);
