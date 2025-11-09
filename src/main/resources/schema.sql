
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS password_reset_tokens CASCADE;
DROP TABLE IF EXISTS cards CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP FUNCTION IF EXISTS update_updated_at_column() CASCADE;


CREATE OR REPLACE FUNCTION update_updated_at_column()
    RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TABLE users (
                       id BIGSERIAL PRIMARY KEY,
                       username VARCHAR(50) UNIQUE NOT NULL,
                       password VARCHAR(255) NOT NULL,
                       email VARCHAR(100) UNIQUE NOT NULL,
                       phone_number VARCHAR(20) NOT NULL,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE categories (
                            id BIGSERIAL PRIMARY KEY,
                            name VARCHAR(100) NOT NULL,
                            description TEXT,
                            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE products (
                          id BIGSERIAL PRIMARY KEY,
                          name VARCHAR(255) NOT NULL,
                          description TEXT,
                          price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
                          quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
                          category_id BIGINT REFERENCES categories(id) ON DELETE SET NULL,
                          image_url VARCHAR(500),
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE cards (
                       id BIGSERIAL PRIMARY KEY,
                       user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
                       card_number VARCHAR(16) NOT NULL,
                       expiry_date VARCHAR(7) NOT NULL,
                       balance DECIMAL(10, 2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       CONSTRAINT unique_card_number UNIQUE (card_number)
);


CREATE TABLE orders (
                        id BIGSERIAL PRIMARY KEY,
                        user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
                        card_id BIGINT REFERENCES cards(id) ON DELETE SET NULL,
                        total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0),
                        status VARCHAR(50) DEFAULT 'COMPLETED',
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE order_items (
                             id BIGSERIAL PRIMARY KEY,
                             order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
                           product_id BIGINT REFERENCES products(id) ON DELETE SET NULL,
                             quantity INTEGER NOT NULL CHECK (quantity > 0),
                             price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
                             created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE password_reset_tokens (
                                       id BIGSERIAL PRIMARY KEY,
                                       user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
                                       token VARCHAR(255) UNIQUE NOT NULL,
                                       expiry_date TIMESTAMP NOT NULL,
                                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at
    BEFORE UPDATE ON products
    FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();


CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_cards_user ON cards(user_id);
CREATE INDEX idx_cards_number ON cards(card_number);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_created ON orders(created_at DESC);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_reset_tokens_token ON password_reset_tokens(token);
CREATE INDEX idx_reset_tokens_user ON password_reset_tokens(user_id);


INSERT INTO categories (name, description) VALUES
                                               ('Elektronika', 'Turli xil elektronika mahsulotlari'),
                                               ('Telefonlar', 'Smartfonlar va mobil telefonlar'),
                                               ('Kiyimlar', 'Erkaklar va ayollar kiyimlari'),
                                               ('Kitoblar', 'Turli janrdagi kitoblar'),
                                               ('Kompyuterlar', 'Noutbuklar va kompyuter aksessuarlari'),
                                               ('Oziq-ovqat', 'Oziq-ovqat mahsulotlari'),
                                               ('Sport', 'Sport buyumlari va aksessuarlar');

-- 6.2 USERLAR (Password: "password123" - BCrypt hash)
INSERT INTO users (username, password, email, phone_number) VALUES
                                                                ('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6V.tK', 'admin@magazine.uz', '+998901234567'),
                                                                ('testuser', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6V.tK', 'test@magazine.uz', '+998901234568'),
                                                                ('john_doe', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6V.tK', 'john@example.com', '+998901234569'),
                                                                ('jane_smith', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6V.tK', 'jane@example.com', '+998901234570');

INSERT  INTO users(username, password, email, phone_number) values
                                                                ('asilbek','$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6V.tK','asilbek@gmail.com','976792208');
-- 6.3 MAHSULOTLAR

-- Elektronika
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('Samsung Smart TV 55"', '4K Ultra HD Smart TV, HDR10+, Tizen OS', 7500000, 15, 1, 'https://images.samsung.com/tv.jpg'),
                                                                                      ('Sony PlayStation 5', 'Yangi avlod o''yin konsoli, 825GB SSD', 6500000, 8, 1, 'https://images.sony.com/ps5.jpg'),
                                                                                      ('Apple AirPods Pro 2', 'Shovqinni bekor qiluvchi quloqchin', 2500000, 25, 1, 'https://images.apple.com/airpods.jpg'),
                                                                                      ('Xiaomi Mi Band 7', 'Fitness tracker, AMOLED display', 450000, 50, 1, 'https://images.xiaomi.com/band7.jpg');

-- Telefonlar
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('iPhone 15 Pro Max', '256GB, Titanium Blue, A17 Pro chip', 18000000, 10, 2, 'https://images.apple.com/iphone15.jpg'),
                                                                                      ('Samsung Galaxy S24 Ultra', '512GB, Phantom Black, S Pen', 16000000, 12, 2, 'https://images.samsung.com/s24.jpg'),
                                                                                      ('Xiaomi 14 Pro', '256GB, Ceramic Black, Snapdragon 8 Gen 3', 8500000, 20, 2, 'https://images.xiaomi.com/14pro.jpg'),
                                                                                      ('Google Pixel 8 Pro', '256GB, Obsidian, Tensor G3', 12000000, 8, 2, 'https://images.google.com/pixel8.jpg'),
                                                                                      ('OnePlus 12', '256GB, Flowy Emerald, Snapdragon 8 Gen 3', 9000000, 15, 2, 'https://images.oneplus.com/12.jpg'),
                                                                                      ('POCO X6 Pro', '256GB, Black, Dimensity 8300', 4500000, 30, 2, 'https://images.poco.com/x6pro.jpg');

-- Kiyimlar
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('Nike Air Force 1', 'Klassik oq krossovka, 100% original', 1200000, 25, 3, 'https://images.nike.com/airforce1.jpg'),
                                                                                      ('Adidas Ultraboost', 'Yugurishga mo''ljallangan, Boost texnologiyasi', 1500000, 18, 3, 'https://images.adidas.com/ultraboost.jpg'),
                                                                                      ('Zara Leather Jacket', 'Qora charm kurtka, 100% natural teri', 3500000, 10, 3, 'https://images.zara.com/jacket.jpg'),
                                                                                      ('Levi''s 501 Jeans', 'Klassik ko''k jinsi shim', 800000, 40, 3, 'https://images.levis.com/501.jpg'),
                                                                                      ('H&M Cotton T-Shirt', 'Pamukli futbolka, turli ranglar', 150000, 100, 3, 'https://images.hm.com/tshirt.jpg');

-- Kitoblar
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('O''tkan kunlar - Abdulla Qodiriy', 'O''zbek klassik adabiyoti', 45000, 50, 4, 'https://images.books.uz/otkankunlar.jpg'),
                                                                                      ('Atomic Habits - James Clear', 'Kichik odatlar, katta natijalar', 120000, 30, 4, 'https://images.books.com/atomichabits.jpg'),
                                                                                      ('Rich Dad Poor Dad', 'Robert Kiyosaki moliyaviy savodxonlik', 95000, 40, 4, 'https://images.books.com/richdad.jpg'),
                                                                                      ('Ikki eshik orasi - O''tkir Hoshimov', 'O''zbek zamonaviy adabiyoti', 50000, 35, 4, 'https://images.books.uz/ikkieshik.jpg'),
                                                                                      ('The Subtle Art of Not Giving a F*ck', 'Mark Manson hayot falsafasi', 110000, 25, 4, 'https://images.books.com/subtleart.jpg');

-- Kompyuterlar
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('MacBook Pro 14" M3', '16GB RAM, 512GB SSD, Space Black', 25000000, 8, 5, 'https://images.apple.com/macbookpro.jpg'),
                                                                                      ('Dell XPS 15', 'Intel i7, 32GB RAM, 1TB SSD, RTX 4060', 22000000, 6, 5, 'https://images.dell.com/xps15.jpg'),
                                                                                      ('ASUS ROG Strix', 'Gaming laptop, AMD Ryzen 9, RTX 4070', 28000000, 5, 5, 'https://images.asus.com/rog.jpg'),
                                                                                      ('Logitech MX Master 3S', 'Simsiz sichqoncha, erganomik', 850000, 30, 5, 'https://images.logitech.com/mx3s.jpg'),
                                                                                      ('Keychron K2 Keyboard', 'Mexanik klaviatura, RGB backlight', 1200000, 20, 5, 'https://images.keychron.com/k2.jpg');

-- Oziq-ovqat
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('Coca Cola 1.5L', 'Gazlangan ichimlik', 12000, 200, 6, 'https://images.cocacola.com/bottle.jpg'),
                                                                                      ('Lay''s Chips Original', '150g, kartoshka chipsi', 15000, 150, 6, 'https://images.lays.com/original.jpg'),
                                                                                      ('Snickers Chocolate', '50g, shokoladli bar', 8000, 300, 6, 'https://images.snickers.com/bar.jpg'),
                                                                                      ('Red Bull Energy Drink', '250ml, energetik ichimlik', 18000, 100, 6, 'https://images.redbull.com/can.jpg'),
                                                                                      ('Pringles Original', '165g, kartoshka chipsi', 25000, 80, 6, 'https://images.pringles.com/original.jpg');

-- Sport
INSERT INTO products (name, description, price, quantity, category_id, image_url) VALUES
                                                                                      ('Adidas Football Size 5', 'Professional futbol to''pi', 350000, 25, 7, 'https://images.adidas.com/ball.jpg'),
                                                                                      ('Nike Dri-FIT Running Shirt', 'Sport futbolka, ter o''tkazuvchi', 280000, 40, 7, 'https://images.nike.com/drifitshirt.jpg'),
                                                                                      ('Yoga Mat Premium', 'Yoga va fitnes uchun gilam, 6mm', 180000, 35, 7, 'https://images.sport.com/yogamat.jpg'),
                                                                                      ('Dumbbells Set 20kg', 'Gantel to''plami, 2x10kg', 650000, 15, 7, 'https://images.sport.com/dumbbells.jpg'),
                                                                                      ('Resistance Bands Set', 'Elastik lentalar to''plami, 5 dona', 120000, 50, 7, 'https://images.sport.com/bands.jpg');

-- 6.4 KARTALAR
INSERT INTO cards (user_id, card_number, expiry_date, balance) VALUES
                                                                   (1, '8600123456789012', '12/26', 50000000),
                                                                   (1, '8600987654321098', '06/27', 25000000),
                                                                   (2, '8600111122223333', '03/26', 15000000),
                                                                   (3, '8600444455556666', '09/25', 8000000),
                                                                   (4, '8600777788889999', '11/26', 30000000);

-- 6.5 BUYURTMALAR
INSERT INTO orders (user_id, card_id, total_amount, status, created_at) VALUES
                                                                            (2, 3, 18450000, 'COMPLETED', CURRENT_TIMESTAMP - INTERVAL '5 days'),
                                                                            (3, 4, 4500000, 'COMPLETED', CURRENT_TIMESTAMP - INTERVAL '3 days'),
                                                                            (4, 5, 9800000, 'COMPLETED', CURRENT_TIMESTAMP - INTERVAL '1 day'),
                                                                            (2, 3, 2620000, 'COMPLETED', CURRENT_TIMESTAMP - INTERVAL '2 hours');

-- 6.6 BUYURTMA MAHSULOTLARI
INSERT INTO order_items (order_id, product_id, quantity, price, created_at) VALUES
                                                                                (1, 5, 1, 18000000, CURRENT_TIMESTAMP - INTERVAL '5 days'),
                                                                                (1, 4, 1, 450000, CURRENT_TIMESTAMP - INTERVAL '5 days'),
                                                                                (2, 10, 1, 4500000, CURRENT_TIMESTAMP - INTERVAL '3 days'),
                                                                                (3, 7, 1, 8500000, CURRENT_TIMESTAMP - INTERVAL '1 day'),
                                                                                (3, 11, 1, 1200000, CURRENT_TIMESTAMP - INTERVAL '1 day'),
                                                                                (3, 17, 1, 120000, CURRENT_TIMESTAMP - INTERVAL '1 day'),
                                                                                (4, 11, 2, 1200000, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
                                                                                (4, 18, 2, 110000, CURRENT_TIMESTAMP - INTERVAL '2 hours');



SELECT 'Users: ' || COUNT(*) FROM users;
SELECT 'Categories: ' || COUNT(*) FROM categories;
SELECT 'Products: ' || COUNT(*) FROM products;
SELECT 'Cards: ' || COUNT(*) FROM cards;
SELECT 'Orders: ' || COUNT(*) FROM orders;
SELECT 'Order Items: ' || COUNT(*) FROM order_items;

-- ============================================
-- TAYYOR!
-- Test login ma'lumotlari:
-- Username: admin, Password: password123
-- Username: testuser, Password: password123
-- ============================================


ALTER TABLE cards
    ALTER COLUMN balance TYPE DOUBLE PRECISION;

SELECT *from users;

Select *from products;