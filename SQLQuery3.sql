
USE master;
GO

IF DB_ID(N'RemontCompanyDB') IS NOT NULL
BEGIN
    ALTER DATABASE RemontCompanyDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RemontCompanyDB;
END
GO

CREATE DATABASE RemontCompanyDB COLLATE Cyrillic_General_CI_AS;
GO

USE RemontCompanyDB;
GO

CREATE TABLE Роли (
    КодРоли      int IDENTITY(1,1) NOT NULL,
    НаименованиеРоли    nvarchar(50)      NOT NULL,
    CONSTRAINT PK_Роли PRIMARY KEY (КодРоли),
    CONSTRAINT UQ_Роли_НаименованиеРоли UNIQUE (НаименованиеРоли)
);
GO

CREATE TABLE Пользователи (
    КодПользователя      int IDENTITY(1,1) NOT NULL,
    Фамилия    nvarchar(50)      NOT NULL,
    Имя   nvarchar(50)      NOT NULL,
    Отчество  nvarchar(50)      NULL,
    Логин       nvarchar(50)      NOT NULL,
    КодРоли      int               NOT NULL,
    CONSTRAINT PK_Пользователи PRIMARY KEY (КодПользователя),
    CONSTRAINT UQ_Пользователи_Логин UNIQUE (Логин),
    CONSTRAINT FK_Пользователи_Роли FOREIGN KEY (КодРоли) REFERENCES Роли (КодРоли) ON DELETE NO ACTION
);
GO


CREATE TABLE Категории (
    КодКатегории    int IDENTITY(1,1) NOT NULL,
    НаименованиеКатегории  nvarchar(100)     NOT NULL,
    CONSTRAINT PK_Категории PRIMARY KEY (КодКатегории),
    CONSTRAINT UQ_Категории_НаименованиеКатегории UNIQUE (НаименованиеКатегории)
);
GO


CREATE TABLE Подкатегории (
    КодПодкатегории    int IDENTITY(1,1) NOT NULL,
    НаименованиеПодкатегории  nvarchar(100)     NOT NULL,
    КодКатегории       int               NOT NULL,
    CONSTRAINT PK_Подкатегории PRIMARY KEY (КодПодкатегории),
    CONSTRAINT UQ_Подкатегории_КатегорияПодкатегория UNIQUE (КодКатегории, НаименованиеПодкатегории),
    CONSTRAINT FK_Подкатегории_Категории FOREIGN KEY (КодКатегории) REFERENCES Категории (КодКатегории) ON DELETE NO ACTION
);
GO


CREATE TABLE Товары (
    КодТовара      int IDENTITY(1,1) NOT NULL,
    НаименованиеТовара    nvarchar(150)     NOT NULL,
    Производитель   nvarchar(100)     NOT NULL,
    КодКатегории     int               NOT NULL,
    Описание    nvarchar(max)     NULL,
    Состав    nvarchar(max)     NULL,
    ПутьКИзображению      nvarchar(260)     NULL,
    Цена          decimal(18,2)     NOT NULL,
    CONSTRAINT PK_Товары PRIMARY KEY (КодТовара),
    CONSTRAINT CK_Товары_Цена CHECK (Цена >= 0),
    CONSTRAINT FK_Товары_Категории FOREIGN KEY (КодКатегории) REFERENCES Категории (КодКатегории) ON DELETE NO ACTION
);
GO

CREATE TABLE Размеры (
    КодРазмера     int IDENTITY(1,1) NOT NULL,
    ЗначениеРазмера  nvarchar(30)      NOT NULL,
    CONSTRAINT PK_Размеры PRIMARY KEY (КодРазмера),
    CONSTRAINT UQ_Размеры_ЗначениеРазмера UNIQUE (ЗначениеРазмера)
);
GO

CREATE TABLE ТоварныеПозиции (
    КодТоварнойПозиции  int IDENTITY(1,1) NOT NULL,
    КодТовара      int               NOT NULL,
    КодРазмера         int               NOT NULL,
    Количество       int               NOT NULL CONSTRAINT DF_ТоварныеПозиции_Количество DEFAULT 0,
    CONSTRAINT PK_ТоварныеПозиции PRIMARY KEY (КодТоварнойПозиции),
    CONSTRAINT CK_ТоварныеПозиции_Количество CHECK (Количество >= 0),
    CONSTRAINT UQ_ТоварныеПозиции_ТоварРазмер UNIQUE (КодТовара, КодРазмера),
    CONSTRAINT FK_ТоварныеПозиции_Товары FOREIGN KEY (КодТовара) REFERENCES Товары (КодТовара) ON DELETE NO ACTION,
    CONSTRAINT FK_ТоварныеПозиции_Размеры FOREIGN KEY (КодРазмера) REFERENCES Размеры (КодРазмера) ON DELETE NO ACTION
);
GO

CREATE TABLE Заказы (
    КодЗаказа      int IDENTITY(1,1) NOT NULL,
    НомерЗаказа  nvarchar(30)      NOT NULL,
    ДатаЗаказа    date              NOT NULL CONSTRAINT DF_Заказы_ДатаЗаказа DEFAULT GETDATE(),
    КодПользователя       int               NOT NULL,
    CONSTRAINT PK_Заказы PRIMARY KEY (КодЗаказа),
    CONSTRAINT UQ_Заказы_НомерЗаказа UNIQUE (НомерЗаказа),
    CONSTRAINT FK_Заказы_Пользователи FOREIGN KEY (КодПользователя) REFERENCES Пользователи (КодПользователя) ON DELETE NO ACTION
);
GO

CREATE TABLE СоставЗаказа (
    КодПозицииЗаказа    int IDENTITY(1,1) NOT NULL,
    КодЗаказа        int               NOT NULL,
    КодТоварнойПозиции  int               NOT NULL,
    Количество       int               NOT NULL,
    ЦенаЗаЕдиницу      decimal(18,2)     NOT NULL,
    CONSTRAINT PK_СоставЗаказа PRIMARY KEY (КодПозицииЗаказа),
    CONSTRAINT CK_СоставЗаказа_Количество CHECK (Количество > 0),
    CONSTRAINT CK_СоставЗаказа_ЦенаЗаЕдиницу CHECK (ЦенаЗаЕдиницу >= 0),
    CONSTRAINT FK_СоставЗаказа_Заказы FOREIGN KEY (КодЗаказа) REFERENCES Заказы (КодЗаказа) ON DELETE CASCADE,
    CONSTRAINT FK_СоставЗаказа_ТоварныеПозиции FOREIGN KEY (КодТоварнойПозиции) REFERENCES ТоварныеПозиции (КодТоварнойПозиции) ON DELETE NO ACTION
);
GO

    
SET NOCOUNT ON;
GO


INSERT INTO Роли (НаименованиеРоли) VALUES
    (N'Пользователь'),
    (N'Менеджер'),
    (N'Администратор');
GO

INSERT INTO Пользователи (Фамилия, Имя, Отчество, Логин, КодРоли) VALUES
    (N'Иванов', N'Сергей', N'Петрович', N'admin1', 3),
    (N'Смирнова', N'Елена', N'Викторовна', N'admin2', 3),
    (N'Кузнецов', N'Алексей', N'Николаевич', N'manager1', 2),
    (N'Попова', N'Ольга', N'Андреевна', N'manager2', 2),
    (N'Соколов', N'Дмитрий', N'Игоревич', N'manager3', 2),
    (N'Лебедев', N'Андрей', N'Михайлович', N'user1', 1),
    (N'Морозова', N'Анна', N'Сергеевна', N'user2', 1),
    (N'Волков', N'Павел', N'Алексеевич', N'user3', 1),
    (N'Новикова', N'Мария', N'Дмитриевна', N'user4', 1),
    (N'Фёдоров', N'Илья', N'Владимирович', N'user5', 1),
    (N'Козлова', N'Татьяна', N'Олеговна', N'user6', 1),
    (N'Орлов', N'Максим', N'Денисович', N'user7', 1),
    (N'Зайцева', N'Ирина', N'Павловна', N'user8', 1),
    (N'Белов', N'Роман', N'Евгеньевич', N'user9', 1),
    (N'Крылова', N'Наталья', N'Ивановна', N'user10', 1);
GO


INSERT INTO Категории (НаименованиеКатегории) VALUES
    (N'Сухие смеси'),
    (N'Отделочные материалы'),
    (N'Крепёж'),
    (N'Сантехника');
GO


INSERT INTO Подкатегории (НаименованиеПодкатегории, КодКатегории) VALUES
    (N'Штукатурки', 1),
    (N'Шпатлёвки', 1),
    (N'Обои', 2),
    (N'Краски', 2),
    (N'Дюбели', 3),
    (N'Саморезы', 3),
    (N'Смесители', 4),
    (N'Трубы', 4);
GO

INSERT INTO Размеры (ЗначениеРазмера) VALUES
    (N'1 кг'),
    (N'5 кг'),
    (N'10 кг'),
    (N'25 кг'),
    (N'1 л'),
    (N'5 л'),
    (N'10 л'),
    (N'1 м'),
    (N'2 м'),
    (N'3 м'),
    (N'1 шт'),
    (N'10 шт'),
    (N'50 шт'),
    (N'100 шт');
GO


INSERT INTO Товары (НаименованиеТовара, Производитель, КодКатегории, Описание, Состав, ПутьКИзображению, Цена) VALUES
    (N'Штукатурка гипсовая «Ротбанд»', N'Knauf', 1, N'Гипсовая штукатурка для выравнивания стен и потолков внутри помещений', N'Гипс, минеральные наполнители, полимерные добавки', N'Images/product_01.jpg', 640.00),
    (N'Штукатурка цементная фасадная CT 29', N'Ceresit', 1, N'Цементная штукатурка для наружных и внутренних работ, устойчива к влаге', N'Портландцемент, кварцевый песок, модифицирующие добавки', N'Images/product_02.jpg', 520.00),
    (N'Штукатурка декоративная «Короед»', N'Волма', 1, N'Декоративная фактурная штукатурка для отделки фасадов', N'Цемент, мраморная крошка, пластификаторы', N'Images/product_03.jpg', 780.00),
    (N'Шпатлёвка финишная «Фуген»', N'Knauf', 1, N'Гипсовая шпатлёвка для заделки швов и финишного выравнивания', N'Гипс, полимерные добавки', N'Images/product_04.jpg', 450.00),
    (N'Шпатлёвка полимерная LR+', N'Vetonit', 1, N'Готовая к применению полимерная шпатлёвка для финишной отделки', N'Полимерное связующее, карбонатный наполнитель', N'Images/product_05.jpg', 690.00),
    (N'Шпатлёвка гипсовая «Старатели»', N'Старатели', 1, N'Гипсовая шпатлёвка для внутренних работ', N'Гипс, известняковый наполнитель', N'Images/product_06.jpg', 380.00),
    (N'Обои флизелиновые «Эрисман»', N'Erismann', 2, N'Флизелиновые обои под покраску, ширина 1,06 м, длина рулона 10 м', N'Флизелин, акриловое покрытие', N'Images/product_07.jpg', 1250.00),
    (N'Обои виниловые на флизелине', N'Marburg', 2, N'Моющиеся виниловые обои с тиснением, длина рулона 10 м', N'Флизелин, винил', N'Images/product_08.jpg', 1890.00),
    (N'Краска водно-дисперсионная для стен', N'Dulux', 2, N'Матовая краска для стен и потолков, высокая укрывистость', N'Акриловая дисперсия, пигменты, вода', N'Images/product_09.jpg', 980.00),
    (N'Краска фасадная «Fasad»', N'Tikkurila', 2, N'Атмосферостойкая краска для минеральных фасадов', N'Акриловая дисперсия, диоксид титана', N'Images/product_10.jpg', 1540.00),
    (N'Краска для потолков', N'Caparol', 2, N'Белая матовая краска для потолков', N'Акриловая дисперсия, диоксид титана', N'Images/product_11.jpg', 720.00),
    (N'Дюбель-гвоздь 6×40', N'Fischer', 3, N'Распорный дюбель-гвоздь для крепления к бетону и кирпичу', N'Полипропилен, оцинкованная сталь', N'Images/product_12.jpg', 290.00),
    (N'Дюбель универсальный 8×50', N'Mungo', 3, N'Универсальный нейлоновый дюбель для различных оснований', N'Полиамид', N'Images/product_13.jpg', 340.00),
    (N'Саморезы по дереву 3,5×35', N'Sormat', 3, N'Саморезы с потайной головкой и острым наконечником', N'Углеродистая сталь, жёлтый цинк', N'Images/product_14.jpg', 260.00),
    (N'Саморезы по металлу 4,2×19', N'Sormat', 3, N'Саморезы с буром для крепления листового металла', N'Углеродистая сталь, оцинковка', N'Images/product_15.jpg', 310.00),
    (N'Смеситель кухонный однорычажный', N'Grohe', 4, N'Однорычажный смеситель для кухни с высоким изливом', N'Латунь, хромированное покрытие', NULL, 4890.00),
    (N'Смеситель для ванны с душем', N'Iddis', 4, N'Смеситель для ванны с переключателем на душ', N'Латунь, хромированное покрытие', NULL, 3790.00),
    (N'Труба полипропиленовая PN20, 20 мм', N'Valtec', 4, N'Труба для систем холодного и горячего водоснабжения', N'Полипропилен PP-R', NULL, 95.00),
    (N'Труба ПВХ канализационная, 50 мм', N'Ostendorf', 4, N'Труба для внутренней канализации', N'Поливинилхлорид', NULL, 140.00),
    (N'Труба металлопластиковая 16 мм', N'Rehau', 4, N'Многослойная труба для отопления и водоснабжения', N'Полиэтилен, алюминий', NULL, 120.00);
GO


INSERT INTO ТоварныеПозиции (КодТовара, КодРазмера, Количество) VALUES
    (1, 1, 90),
    (1, 2, 138),
    (1, 3, 10),
    (1, 4, 75),
    (2, 1, 47),
    (2, 2, 59),
    (2, 3, 75),
    (2, 4, 30),
    (3, 1, 59),
    (3, 2, 139),
    (3, 3, 22),
    (3, 4, 57),
    (4, 1, 137),
    (4, 2, 14),
    (4, 3, 142),
    (4, 4, 101),
    (5, 1, 125),
    (5, 2, 41),
    (5, 3, 97),
    (5, 4, 50),
    (6, 1, 2),
    (6, 2, 1),
    (6, 3, 1),
    (6, 4, 1),
    (7, 11, 17),
    (7, 12, 97),
    (7, 13, 15),
    (7, 14, 107),
    (8, 11, 56),
    (8, 12, 46),
    (8, 13, 90),
    (8, 14, 119),
    (9, 5, 122),
    (9, 6, 32),
    (9, 7, 13),
    (10, 5, 71),
    (10, 6, 45),
    (10, 7, 47),
    (11, 5, 1),
    (11, 6, 1),
    (11, 7, 0),
    (12, 11, 71),
    (12, 12, 139),
    (12, 13, 98),
    (12, 14, 84),
    (13, 11, 12),
    (13, 12, 72),
    (13, 13, 97),
    (13, 14, 61),
    (14, 1, 108),
    (14, 2, 15),
    (14, 3, 25),
    (14, 4, 32),
    (15, 1, 71),
    (15, 2, 33),
    (15, 3, 83),
    (15, 4, 43),
    (16, 11, 3),
    (16, 12, 2),
    (17, 11, 2),
    (17, 12, 1),
    (18, 8, 114),
    (18, 9, 130),
    (18, 10, 134),
    (19, 8, 99),
    (19, 9, 83),
    (19, 10, 32),
    (20, 8, 1),
    (20, 9, 0),
    (20, 10, 1);
GO


INSERT INTO Заказы (НомерЗаказа, ДатаЗаказа, КодПользователя) VALUES
    (N'RK-0001', DATEADD(DAY, 17, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 6),
    (N'RK-0002', DATEADD(DAY, 7, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 7),
    (N'RK-0003', DATEADD(DAY, 4, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 8),
    (N'RK-0004', DATEADD(DAY, 6, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 9),
    (N'RK-0005', DATEADD(DAY, 19, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 10),
    (N'RK-0006', DATEADD(DAY, 9, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 11),
    (N'RK-0007', DATEADD(DAY, 7, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 12),
    (N'RK-0008', DATEADD(DAY, 9, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 13),
    (N'RK-0009', DATEADD(DAY, 26, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 14),
    (N'RK-0010', DATEADD(DAY, 18, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0)), 15),
    (N'RK-0011', DATEADD(DAY, 15, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 6),
    (N'RK-0012', DATEADD(DAY, 18, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 7),
    (N'RK-0013', DATEADD(DAY, 24, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 8),
    (N'RK-0014', DATEADD(DAY, 23, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 9),
    (N'RK-0015', DATEADD(DAY, 12, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 10),
    (N'RK-0016', DATEADD(DAY, 11, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 11),
    (N'RK-0017', DATEADD(DAY, 12, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 12),
    (N'RK-0018', DATEADD(DAY, 9, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 13),
    (N'RK-0019', DATEADD(DAY, 26, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 14),
    (N'RK-0020', DATEADD(DAY, 15, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 2, 0)), 15),
    (N'RK-0021', DATEADD(DAY, 12, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 6),
    (N'RK-0022', DATEADD(DAY, 4, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 7),
    (N'RK-0023', DATEADD(DAY, 24, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 8),
    (N'RK-0024', DATEADD(DAY, 17, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 9),
    (N'RK-0025', DATEADD(DAY, 10, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 10),
    (N'RK-0026', DATEADD(DAY, 26, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 11),
    (N'RK-0027', DATEADD(DAY, 25, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 12),
    (N'RK-0028', DATEADD(DAY, 9, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 13),
    (N'RK-0029', DATEADD(DAY, 17, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 14),
    (N'RK-0030', DATEADD(DAY, 15, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 3, 0)), 15);
GO


INSERT INTO СоставЗаказа (КодЗаказа, КодТоварнойПозиции, Количество, ЦенаЗаЕдиницу) VALUES
    (1, 26, 2, 1250.00),
    (2, 27, 1, 1250.00),
    (2, 5, 2, 520.00),
    (3, 35, 3, 980.00),
    (3, 51, 3, 260.00),
    (4, 45, 2, 290.00),
    (4, 51, 1, 260.00),
    (5, 45, 3, 290.00),
    (5, 27, 4, 1250.00),
    (5, 64, 3, 95.00),
    (6, 50, 4, 260.00),
    (6, 43, 4, 290.00),
    (7, 58, 1, 4890.00),
    (7, 53, 4, 260.00),
    (7, 25, 3, 1250.00),
    (8, 16, 1, 450.00),
    (9, 7, 3, 520.00),
    (9, 59, 1, 4890.00),
    (10, 37, 3, 1540.00),
    (10, 34, 1, 980.00),
    (11, 64, 3, 95.00),
    (11, 12, 2, 780.00),
    (12, 57, 4, 310.00),
    (12, 53, 2, 260.00),
    (12, 10, 1, 780.00),
    (13, 30, 4, 1890.00),
    (14, 46, 4, 340.00),
    (14, 18, 2, 690.00),
    (15, 1, 1, 640.00),
    (15, 62, 3, 95.00),
    (16, 35, 3, 980.00),
    (16, 65, 3, 140.00),
    (17, 27, 1, 1250.00),
    (18, 37, 2, 1540.00),
    (18, 7, 3, 520.00),
    (18, 66, 3, 140.00),
    (19, 42, 3, 290.00),
    (19, 62, 4, 95.00),
    (20, 50, 3, 260.00),
    (20, 45, 3, 290.00),
    (21, 67, 3, 140.00),
    (21, 56, 1, 310.00),
    (22, 10, 1, 780.00),
    (22, 2, 1, 640.00),
    (22, 57, 1, 310.00),
    (23, 26, 4, 1250.00),
    (23, 11, 2, 780.00),
    (24, 62, 4, 95.00),
    (24, 5, 4, 520.00),
    (24, 37, 2, 1540.00),
    (25, 33, 4, 980.00),
    (25, 32, 3, 1890.00),
    (26, 26, 3, 1250.00),
    (26, 16, 4, 450.00),
    (27, 65, 1, 140.00),
    (27, 62, 2, 95.00),
    (28, 44, 3, 290.00),
    (28, 67, 2, 140.00),
    (29, 37, 1, 1540.00),
    (29, 7, 3, 520.00),
    (30, 25, 3, 1250.00),
    (30, 2, 1, 640.00);
GO

PRINT N'База данных RemontCompanyDB создана и заполнена.';
GO