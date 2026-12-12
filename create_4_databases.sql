-- =====================================================================
-- Скрипт створення та наповнення 4 навчальних БД для MySQL Workbench
-- (Комп'ютерна фірма, Вторсировина, Кораблі, Аеропорт)
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. БД «Комп'ютерна фірма»
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS computer_firm;
CREATE DATABASE computer_firm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE computer_firm;

CREATE TABLE Product (
    maker VARCHAR(10) NOT NULL,
    model VARCHAR(50) NOT NULL PRIMARY KEY,
    type VARCHAR(50) NOT NULL
);

CREATE TABLE PC (
    code INT NOT NULL PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    speed SMALLINT NOT NULL,
    ram SMALLINT NOT NULL,
    hd REAL NOT NULL,
    cd VARCHAR(10) NOT NULL,
    price DECIMAL(10,2) NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

CREATE TABLE Laptop (
    code INT NOT NULL PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    speed SMALLINT NOT NULL,
    ram SMALLINT NOT NULL,
    hd REAL NOT NULL,
    price DECIMAL(10,2) NULL,
    screen TINYINT NOT NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

CREATE TABLE Printer (
    code INT NOT NULL PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    color CHAR(1) NOT NULL,
    type VARCHAR(10) NOT NULL,
    price DECIMAL(10,2) NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

INSERT INTO Product (maker, model, type) VALUES
('B', '1121', 'PC'),
('A', '1232', 'PC'),
('A', '1233', 'PC'),
('E', '1260', 'PC'),
('A', '1276', 'Printer'),
('D', '1288', 'Printer'),
('A', '1298', 'Laptop'),
('C', '1321', 'Laptop'),
('A', '1401', 'Printer'),
('A', '1408', 'Printer'),
('D', '1433', 'Printer'),
('E', '1434', 'Printer'),
('B', '1750', 'Laptop'),
('A', '1752', 'Laptop'),
('E', '2111', 'PC'),
('E', '2112', 'PC');

INSERT INTO Laptop (code, model, speed, ram, hd, price, screen) VALUES
(1, '1298', 350, 32, 4, 700.00, 11),
(2, '1321', 500, 64, 8, 970.00, 12),
(3, '1750', 750, 128, 12, 1200.00, 14),
(4, '1298', 600, 64, 10, 1050.00, 15),
(5, '1752', 750, 128, 10, 1150.00, 14),
(6, '1298', 450, 64, 10, 950.00, 12);

INSERT INTO PC (code, model, speed, ram, hd, cd, price) VALUES
(1, '1232', 500, 64, 5, '12x', 600.00),
(2, '1121', 750, 128, 14, '40x', 850.00),
(3, '1233', 500, 64, 5, '12x', 600.00),
(4, '1121', 600, 128, 14, '40x', 850.00),
(5, '1121', 600, 128, 8, '40x', 850.00),
(6, '1233', 750, 128, 20, '50x', 950.00),
(7, '1232', 500, 32, 10, '12x', 400.00),
(8, '1232', 450, 64, 8, '24x', 350.00),
(9, '1232', 450, 32, 10, '24x', 350.00),
(10, '1260', 500, 32, 10, '12x', 350.00),
(11, '1233', 900, 128, 40, '40x', 980.00);

INSERT INTO Printer (code, model, color, type, price) VALUES
(1, '1276', 'n', 'Laser', 400.00),
(2, '1433', 'y', 'Jet', 270.00),
(3, '1434', 'y', 'Jet', 290.00),
(4, '1401', 'n', 'Matrix', 150.00),
(5, '1408', 'n', 'Matrix', 270.00),
(6, '1288', 'n', 'Laser', 400.00);


-- ---------------------------------------------------------------------
-- 2. БД «Фірма прийому вторинної сировини»
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS recycling_firm;
CREATE DATABASE recycling_firm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE recycling_firm;

CREATE TABLE Income (
    code INT NOT NULL PRIMARY KEY,
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    inc DECIMAL(10,2) NOT NULL
);

CREATE TABLE Outcome (
    code INT NOT NULL PRIMARY KEY,
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    `out` DECIMAL(10,2) NOT NULL
);

CREATE TABLE Income_o (
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    inc DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (point, date)
);

CREATE TABLE Outcome_o (
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    `out` DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (point, date)
);

INSERT INTO Income (code, point, date, inc) VALUES
(1, 1, '2001-03-22 00:00:00', 15000.00),
(2, 1, '2001-03-23 00:00:00', 15000.00),
(3, 1, '2001-03-24 00:00:00', 3600.00),
(4, 2, '2001-03-22 00:00:00', 10000.00),
(5, 2, '2001-03-24 00:00:00', 1500.00),
(6, 1, '2001-04-13 00:00:00', 5000.00),
(7, 1, '2001-05-11 00:00:00', 4500.00),
(8, 1, '2001-03-22 00:00:00', 15000.00),
(9, 2, '2001-03-24 00:00:00', 1500.00),
(10, 1, '2001-04-13 00:00:00', 5000.00),
(11, 1, '2001-03-24 00:00:00', 3400.00),
(12, 3, '2001-09-13 00:00:00', 1350.00),
(13, 3, '2001-09-13 00:00:00', 1750.00);

INSERT INTO Outcome (code, point, date, `out`) VALUES
(1, 1, '2001-03-14 00:00:00', 15348.00),
(2, 1, '2001-03-24 00:00:00', 3663.00),
(3, 1, '2001-03-26 00:00:00', 1221.00),
(4, 1, '2001-03-28 00:00:00', 2075.00),
(5, 1, '2001-03-29 00:00:00', 2004.00),
(6, 1, '2001-04-11 00:00:00', 3195.04),
(7, 1, '2001-04-13 00:00:00', 4490.00),
(8, 1, '2001-04-27 00:00:00', 3110.00),
(9, 1, '2001-05-11 00:00:00', 2530.00),
(10, 2, '2001-03-22 00:00:00', 1440.00),
(11, 2, '2001-03-29 00:00:00', 7848.00),
(12, 2, '2001-04-02 00:00:00', 2040.00),
(13, 1, '2001-03-24 00:00:00', 3500.00),
(14, 2, '2001-03-22 00:00:00', 1440.00),
(15, 1, '2001-03-29 00:00:00', 2006.00),
(16, 3, '2001-09-13 00:00:00', 1200.00),
(17, 3, '2001-09-13 00:00:00', 1500.00),
(18, 3, '2001-09-14 00:00:00', 1150.00);

INSERT INTO Income_o (point, date, inc) VALUES
(1, '2001-03-22 00:00:00', 15000.00),
(1, '2001-03-23 00:00:00', 15000.00),
(1, '2001-03-24 00:00:00', 3400.00),
(1, '2001-04-13 00:00:00', 5000.00),
(1, '2001-05-11 00:00:00', 4500.00),
(2, '2001-03-22 00:00:00', 10000.00),
(2, '2001-03-24 00:00:00', 1500.00),
(3, '2001-09-13 00:00:00', 11500.00),
(3, '2001-10-02 00:00:00', 18000.00);

INSERT INTO Outcome_o (point, date, `out`) VALUES
(1, '2001-03-14 00:00:00', 15348.00),
(1, '2001-03-24 00:00:00', 3663.00),
(1, '2001-03-26 00:00:00', 1221.00),
(1, '2001-03-28 00:00:00', 2075.00),
(1, '2001-03-29 00:00:00', 2004.00),
(1, '2001-04-11 00:00:00', 3195.04),
(1, '2001-04-13 00:00:00', 4490.00),
(1, '2001-04-27 00:00:00', 3110.00),
(1, '2001-05-11 00:00:00', 2530.00),
(2, '2001-03-22 00:00:00', 1440.00),
(2, '2001-03-29 00:00:00', 7848.00),
(2, '2001-04-02 00:00:00', 2040.00),
(3, '2001-09-13 00:00:00', 1500.00),
(3, '2001-09-14 00:00:00', 2300.00),
(3, '2002-09-16 00:00:00', 2150.00);


-- ---------------------------------------------------------------------
-- 3. БД «Кораблі»
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS ships_db;
CREATE DATABASE ships_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ships_db;

CREATE TABLE Classes (
    class VARCHAR(50) NOT NULL PRIMARY KEY,
    type VARCHAR(2) NOT NULL,
    country VARCHAR(20) NOT NULL,
    numGuns TINYINT NULL,
    bore REAL NULL,
    displacement INT NULL
);

CREATE TABLE Ships (
    name VARCHAR(50) NOT NULL PRIMARY KEY,
    class VARCHAR(50) NOT NULL,
    launched SMALLINT NULL,
    FOREIGN KEY (class) REFERENCES Classes(class)
);

CREATE TABLE Battles (
    name VARCHAR(20) NOT NULL PRIMARY KEY,
    date DATETIME NOT NULL
);

CREATE TABLE Outcomes (
    ship VARCHAR(50) NOT NULL,
    battle VARCHAR(20) NOT NULL,
    result VARCHAR(10) NOT NULL,
    PRIMARY KEY (ship, battle),
    FOREIGN KEY (battle) REFERENCES Battles(name)
);

INSERT INTO Classes (class, type, country, numGuns, bore, displacement) VALUES
('Bismarck', 'bb', 'Germany', 8, 15, 42000),
('Iowa', 'bb', 'USA', 9, 16, 46000),
('Kongo', 'bc', 'Japan', 8, 14, 32000),
('North Carolina', 'bb', 'USA', 12, 16, 37000),
('Renown', 'bc', 'Gt. Britain', 6, 15, 32000),
('Revenge', 'bb', 'Gt. Britain', 8, 15, 29000),
('Tennessee', 'bb', 'USA', 12, 14, 32000),
('Yamato', 'bb', 'Japan', 9, 18, 65000);

INSERT INTO Ships (name, class, launched) VALUES
('California', 'Tennessee', 1921),
('Haruna', 'Kongo', 1916),
('Hiei', 'Kongo', 1914),
('Iowa', 'Iowa', 1943),
('Kirishima', 'Kongo', 1915),
('Kongo', 'Kongo', 1913),
('Missouri', 'Iowa', 1944),
('Musashi', 'Yamato', 1942),
('New Jersey', 'Iowa', 1943),
('North Carolina', 'North Carolina', 1941),
('Ramillies', 'Revenge', 1917),
('Renown', 'Renown', 1916),
('Repulse', 'Renown', 1916),
('Resolution', 'Renown', 1916),
('Revenge', 'Revenge', 1916),
('Royal Oak', 'Revenge', 1916),
('Royal Sovereign', 'Revenge', 1916),
('South Dakota', 'North Carolina', 1941),
('Tennessee', 'Tennessee', 1920),
('Washington', 'North Carolina', 1941),
('Wisconsin', 'Iowa', 1944),
('Yamato', 'Yamato', 1941);

INSERT INTO Battles (name, date) VALUES
('#Cuba62a', '1962-10-20 00:00:00'),
('#Cuba62b', '1962-10-25 00:00:00'),
('Guadalcanal', '1942-11-15 00:00:00'),
('North Atlantic', '1941-05-25 00:00:00'),
('North Cape', '1943-12-26 00:00:00'),
('Surigao Strait', '1944-10-25 00:00:00');

INSERT INTO Outcomes (ship, battle, result) VALUES
('Bismarck', 'North Atlantic', 'sunk'),
('California', 'Guadalcanal', 'damaged'),
('California', 'Surigao Strait', 'OK'),
('Duke of York', 'North Cape', 'OK'),
('Fuso', 'Surigao Strait', 'sunk'),
('Hood', 'North Atlantic', 'sunk'),
('King George V', 'North Atlantic', 'OK'),
('Kirishima', 'Guadalcanal', 'sunk'),
('Prince of Wales', 'North Atlantic', 'damaged'),
('Rodney', 'North Atlantic', 'OK'),
('Scharnhorst', 'North Cape', 'sunk'),
('South Dakota', 'Guadalcanal', 'damaged'),
('Tennessee', 'Surigao Strait', 'OK'),
('Washington', 'Guadalcanal', 'OK'),
('West Virginia', 'Surigao Strait', 'OK'),
('Yamashiro', 'Surigao Strait', 'sunk');


-- ---------------------------------------------------------------------
-- 4. БД «Аеропорт»
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS airport_db;
CREATE DATABASE airport_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE airport_db;

CREATE TABLE Company (
    ID_comp INT NOT NULL PRIMARY KEY,
    name CHAR(10) NOT NULL
);

CREATE TABLE Trip (
    trip_no INT NOT NULL PRIMARY KEY,
    ID_comp INT NOT NULL,
    plane CHAR(10) NOT NULL,
    town_from CHAR(25) NOT NULL,
    town_to CHAR(25) NOT NULL,
    time_out DATETIME NOT NULL,
    time_in DATETIME NOT NULL,
    FOREIGN KEY (ID_comp) REFERENCES Company(ID_comp)
);

CREATE TABLE Passenger (
    ID_psg INT NOT NULL PRIMARY KEY,
    name CHAR(20) NOT NULL
);

CREATE TABLE Pass_in_trip (
    trip_no INT NOT NULL,
    date DATETIME NOT NULL,
    ID_psg INT NOT NULL,
    place CHAR(10) NOT NULL,
    PRIMARY KEY (trip_no, date, ID_psg),
    FOREIGN KEY (trip_no) REFERENCES Trip(trip_no),
    FOREIGN KEY (ID_psg) REFERENCES Passenger(ID_psg)
);

INSERT INTO Company (ID_comp, name) VALUES
(1, 'Don_avia'),
(2, 'Aeroflot'),
(3, 'Dale_avia'),
(4, 'air France'),
(5, 'British_AW');

INSERT INTO Trip (trip_no, ID_comp, plane, town_from, town_to, time_out, time_in) VALUES
(1100, 4, 'Boeing', 'Rostov', 'Paris', '1900-01-01 14:30:00', '1900-01-01 17:50:00'),
(1101, 4, 'Boeing', 'Paris', 'Rostov', '1900-01-01 08:12:00', '1900-01-01 11:45:00'),
(1123, 3, 'TU-154', 'Rostov', 'Vladivostok', '1900-01-01 16:20:00', '1900-01-01 03:40:00'),
(1124, 3, 'TU-154', 'Vladivostok', 'Rostov', '1900-01-01 09:00:00', '1900-01-01 19:50:00'),
(1145, 2, 'IL-86', 'Moscow', 'Rostov', '1900-01-01 09:35:00', '1900-01-01 11:23:00'),
(1146, 2, 'IL-86', 'Rostov', 'Moscow', '1900-01-01 17:55:00', '1900-01-01 20:01:00'),
(1181, 1, 'TU-134', 'Rostov', 'Moscow', '1900-01-01 06:12:00', '1900-01-01 08:01:00'),
(1182, 1, 'TU-134', 'Moscow', 'Rostov', '1900-01-01 12:35:00', '1900-01-01 14:30:00'),
(1187, 1, 'TU-134', 'Rostov', 'Moscow', '1900-01-01 15:42:00', '1900-01-01 17:39:00'),
(1188, 1, 'TU-134', 'Moscow', 'Rostov', '1900-01-01 22:50:00', '1900-01-01 00:48:00'),
(1195, 1, 'TU-154', 'Rostov', 'Moscow', '1900-01-01 23:30:00', '1900-01-01 01:11:00'),
(1196, 1, 'TU-154', 'Moscow', 'Rostov', '1900-01-01 04:00:00', '1900-01-01 05:45:00'),
(7771, 5, 'Boeing', 'London', 'Singapore', '1900-01-01 01:00:00', '1900-01-01 11:00:00'),
(7772, 5, 'Boeing', 'Singapore', 'London', '1900-01-01 12:00:00', '1900-01-01 02:00:00'),
(7773, 5, 'Boeing', 'London', 'Singapore', '1900-01-01 03:00:00', '1900-01-01 13:00:00'),
(7774, 5, 'Boeing', 'Singapore', 'London', '1900-01-01 14:00:00', '1900-01-01 06:00:00'),
(7775, 5, 'Boeing', 'London', 'Singapore', '1900-01-01 09:00:00', '1900-01-01 20:00:00'),
(7776, 5, 'Boeing', 'Singapore', 'London', '1900-01-01 18:00:00', '1900-01-01 08:00:00'),
(7777, 5, 'Boeing', 'London', 'Singapore', '1900-01-01 18:00:00', '1900-01-01 06:00:00'),
(7778, 5, 'Boeing', 'Singapore', 'London', '1900-01-01 22:00:00', '1900-01-01 12:00:00'),
(8881, 5, 'Boeing', 'London', 'Paris', '1900-01-01 03:00:00', '1900-01-01 04:00:00'),
(8882, 5, 'Boeing', 'Paris', 'London', '1900-01-01 22:00:00', '1900-01-01 23:00:00');

INSERT INTO Passenger (ID_psg, name) VALUES
(1, 'Bruce Willis'),
(2, 'George Clooney'),
(3, 'Kevin Costner'),
(4, 'Donald Sutherland'),
(5, 'Jennifer Lopez'),
(6, 'Ray Liotta'),
(7, 'Samuel L. Jackson'),
(8, 'Nikole Kidman'),
(9, 'Alan Rickman'),
(10, 'Kurt Russell'),
(11, 'Harrison Ford'),
(12, 'Russell Crowe'),
(13, 'Steve Martin'),
(14, 'Michael Caine'),
(15, 'Angelina Jolie'),
(16, 'Mel Gibson'),
(17, 'Michael Douglas'),
(18, 'John Travolta'),
(19, 'Sylvester Stallone'),
(20, 'Tommy Lee Jones'),
(21, 'Catherine Zeta-Jones'),
(22, 'Antonio Banderas'),
(23, 'Kim Basinger'),
(24, 'Sam Neill'),
(25, 'Gary Oldman'),
(26, 'Clint Eastwood'),
(27, 'Brad Pitt'),
(28, 'Johnny Depp'),
(29, 'Pierce Brosnan'),
(30, 'Sean Connery'),
(31, 'Bruce Willis'),
(37, 'Mullah Omar');

INSERT INTO Pass_in_trip (trip_no, date, ID_psg, place) VALUES
(1100, '2003-04-29 00:00:00', 1, '1a'),
(1123, '2003-04-05 00:00:00', 3, '2a'),
(1123, '2003-04-08 00:00:00', 1, '4c'),
(1123, '2003-04-08 00:00:00', 6, '4b'),
(1124, '2003-04-02 00:00:00', 2, '2d'),
(1145, '2003-04-05 00:00:00', 3, '2c'),
(1145, '2003-04-25 00:00:00', 5, '1d'),
(1181, '2003-04-01 00:00:00', 1, '1a'),
(1181, '2003-04-01 00:00:00', 6, '1b'),
(1181, '2003-04-01 00:00:00', 8, '3c'),
(1181, '2003-04-13 00:00:00', 5, '1b'),
(1182, '2003-04-13 00:00:00', 5, '4b'),
(1182, '2003-04-13 00:00:00', 9, '6d'),
(1187, '2003-04-14 00:00:00', 8, '3a'),
(1187, '2003-04-14 00:00:00', 10, '3d'),
(1188, '2003-04-01 00:00:00', 8, '3a'),
(7771, '2005-11-04 00:00:00', 11, '4a'),
(7771, '2005-11-07 00:00:00', 11, '1b'),
(7771, '2005-11-07 00:00:00', 37, '1c'),
(7771, '2005-11-09 00:00:00', 11, '5a'),
(7771, '2005-11-14 00:00:00', 14, '4d'),
(7771, '2005-11-16 00:00:00', 14, '5d'),
(7772, '2005-11-07 00:00:00', 12, '1d'),
(7772, '2005-11-07 00:00:00', 37, '1a'),
(7772, '2005-11-29 00:00:00', 10, '3a'),
(7772, '2005-11-29 00:00:00', 13, '1b'),
(7772, '2005-11-29 00:00:00', 14, '1c'),
(7773, '2005-11-07 00:00:00', 13, '2d'),
(7778, '2005-11-05 00:00:00', 10, '2a'),
(8881, '2005-11-08 00:00:00', 37, '1d'),
(8882, '2005-11-06 00:00:00', 37, '1a'),
(8882, '2005-11-13 00:00:00', 14, '3d');
