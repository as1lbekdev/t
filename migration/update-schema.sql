ALTER TABLE categorie
DROP
CONSTRAINT categorie_parent_id_fkey;

ALTER TABLE categorys
DROP
CONSTRAINT categorys_parent_id_fkey;

ALTER TABLE category
DROP
CONSTRAINT fk2y94svpmqttx80mshyny85wqr;

ALTER TABLE order_item
DROP
CONSTRAINT fk551losx9j75ss5d6bfsqvijna;

ALTER TABLE cart_item
DROP
CONSTRAINT fkjcyd5wv4igqnw413rgxbfu4nv;

ALTER TABLE product
DROP
CONSTRAINT product_category_id_fkey;

ALTER TABLE order_items
    ADD CONSTRAINT FK_ORDER_ITEMS_ON_ORDER FOREIGN KEY (order_id) REFERENCES orders (id);

DROP TABLE cart_item CASCADE;

DROP TABLE categorie CASCADE;

DROP TABLE category CASCADE;

DROP TABLE categorys CASCADE;

DROP TABLE order_item CASCADE;

DROP TABLE product CASCADE;

ALTER TABLE cards
DROP
COLUMN balance;

ALTER TABLE cards
    ADD balance DOUBLE PRECISION NOT NULL;

ALTER TABLE order_items
DROP
COLUMN price;

ALTER TABLE order_items
    ADD price DOUBLE PRECISION NOT NULL;

ALTER TABLE products
DROP
COLUMN price;

ALTER TABLE products
    ADD price DOUBLE PRECISION NOT NULL;

ALTER TABLE orders
DROP
COLUMN total_amount;

ALTER TABLE orders
    ADD total_amount DOUBLE PRECISION NOT NULL;

ALTER TABLE password_reset_tokens
    ALTER COLUMN user_id SET NOT NULL;