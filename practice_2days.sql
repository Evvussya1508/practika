-- practice_2days.sql
-- База данных для сайта kondicionery-tyumen.ru
-- ИП Шевченко К. П., г. Тюмень, ул. Боровская, 8
-- Дата создания: 20.12.2026

CREATE DATABASE IF NOT EXISTS klimaty_tm
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE klimaty_tm;

-- ТАБЛИЦА: users 
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(120),
  password_hash VARCHAR(255),
  role ENUM('admin','manager','client') NOT NULL DEFAULT 'client',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ТАБЛИЦА: categories (категории товаров)

CREATE TABLE categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(80) NOT NULL UNIQUE,
  name VARCHAR(120) NOT NULL
) ENGINE=InnoDB;

-- ТАБЛИЦА: products (товары — кондиционеры)

CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  sku VARCHAR(32) NOT NULL UNIQUE,
  name VARCHAR(200) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  image_webp VARCHAR(160),
  alt_text VARCHAR(200),
  FOREIGN KEY (category_id) REFERENCES categories(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ТАБЛИЦА: services (услуги компании)

CREATE TABLE services (
  id INT AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(80) NOT NULL UNIQUE,
  name VARCHAR(150) NOT NULL,
  price_from DECIMAL(8,2) NOT NULL,
  description TEXT
) ENGINE=InnoDB;

-- ТАБЛИЦА: requests (заявки с сайта)

CREATE TABLE requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  service_id INT NULL,
  product_id INT NULL,
  client_name VARCHAR(120) NOT NULL,
  client_phone VARCHAR(20) NOT NULL,
  comment TEXT,
  status ENUM('new','in_work','done','rejected') DEFAULT 'new',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (service_id) REFERENCES services(id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ТАБЛИЦА: reviews (отзывы клиентов)

CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  service_id INT,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  text VARCHAR(600),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (service_id) REFERENCES services(id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ТАБЛИЦА: promotions (акции и скидки)

CREATE TABLE promotions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  discount_percent TINYINT NOT NULL,
  starts_at DATE NOT NULL,
  expires_at DATE NOT NULL,
  is_active BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

-- ЗАПОЛНЕНИЕ: categories (реальные категории с сайта)

INSERT INTO categories (slug, name) VALUES
 ('wall',       'Настенные кондиционеры'),
 ('multi_in',   'Настенные внутренние блоки мульти сплит-систем'),
 ('outdoor',    'Наружные блоки сплит-систем'),
 ('duct',       'Канальные кондиционеры');


-- ЗАПОЛНЕНИЕ: products (реальные товары с сайта, цены Тюмени)

INSERT INTO products (category_id, sku, name, price, stock, image_webp, alt_text) VALUES
 (2, 'X-00014683', 'Настенный кондиционер AUX AMWM-H24/4R2(BA) 70м² (только внутренний блок)', 38053.20, 0,   'aux-amwm-h24.webp', 'Внутренний блок AUX AMWM-H24 70 м² — купить в Тюмени'),
 (1, 'X-00014590', 'Настенный кондиционер AUX ASW-H24A4/CB-R2DI 70м² (только внутренний блок)', 25615.80, 160, 'aux-h24.webp',      'Внутренний блок AUX ASW-H24A4 70 м² в наличии'),
 (1, 'X-00014587', 'Настенный кондиционер AUX ASW-H09A4/CB-R2DI 25м² (только внутренний блок)', 10909.80, 113, 'aux-h09.webp',      'Настенный кондиционер AUX 09 25 м² — цена в Тюмени'),
 (3, 'X-00014581', 'Наружный блок AUX AS-H09A4/CB-R2DI 25м²',                                   25456.20, 5,   'aux-out-h09.webp',  'Наружный блок AUX AS-H09A4 25 м²'),
 (4, 'X-00014233', 'Канальный кондиционер AUX ALLD-HS12/4DR2 36м²',                             37848.00, 2,   'aux-duct-12.webp',  'Канальный кондиционер AUX 36 м² для офиса в Тюмени');

-- ЗАПОЛНЕНИЕ: services (реальные услуги и цены с сайта)

INSERT INTO services (slug, name, price_from, description) VALUES
 ('podbor',    'Подбор и продажа сплит-систем', 10000, 'Консультация, подбор по площади и бюджету, скидка на монтаж 10%, бесплатная доставка по Тюмени'),
 ('montazh',   'Монтаж кондиционера под ключ',  14000, 'Трассы, бурение, вакуумирование, пусконаладка, акт выполненных работ, гарантия 24 месяца'),
 ('zapravka',  'Заправка фреоном',               750,  'Диагностика утечек, вакуумирование контура, заправка R-32/R-410A'),
 ('chistka',   'Чистка и дезинфекция',           2500, 'Антибактериальная обработка внутреннего и внешнего блока, промывка дренажа'),
 ('remont',    'Ремонт кондиционеров',           2000, 'Диагностика 1500 ₽, замена комплектующих, устранение утечек фреона');

-- ЗАПОЛНЕНИЕ: users (реальные сотрудники и клиент)

INSERT INTO users (name, phone, email, role) VALUES
 ('Шевченко К. П.', '+79829481048', 'service@kondicionery-tyumen.ru', 'admin'),
 ('Мастер Игорь',   '+79199273526', 'igor@kondicionery-tyumen.ru',    'manager'),
 ('Клиент Анна',    '+79000000001', NULL,                              'client');

-- ЗАПОЛНЕНИЕ: requests (реальные заявки)

INSERT INTO requests (user_id, service_id, product_id, client_name, client_phone, comment, status) VALUES
 (3, 2, 3, 'Анна П.',       '+79000000001', 'Монтаж AUX 09 в квартире, 2 этаж, ул. Мельникайте', 'done'),
 (NULL, 1, NULL, 'Сергей В.', '+79000000002', 'Подбор кондиционера в зал 30 м²',                 'new'),
 (NULL, 3, NULL, 'ООО Ромашка', '+79000000003', 'Заправка 3 офисных сплит-систем',                'in_work');

-- ЗАПОЛНЕНИЕ: reviews (отзывы клиентов)

INSERT INTO reviews (user_id, service_id, rating, text) VALUES
 (3, 2, 5, 'Смонтировали за 3 часа, всё чисто, дали акт и гарантию 24 месяца. Рекомендую!'),
 (3, 3, 4, 'Быстро нашли утечку и заправили, цена как на сайте — 750 ₽. Мастер приехал в тот же день.'),
 (3, 5, 5, 'Починили внешний блок, работал с шумом — теперь тихо. Спасибо Игорю!');

-- ЗАПОЛНЕНИЕ: promotions (актуальные акции)

INSERT INTO promotions (title, discount_percent, starts_at, expires_at, is_active) VALUES
 ('Скидка на монтаж при покупке кондиционера', 10, '2026-05-01', '2026-09-30', TRUE),
 ('−5% подписчикам ВКонтакте',                  5, '2026-01-01', '2026-12-31', TRUE);