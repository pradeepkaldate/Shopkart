-- Seed data loaded after Hibernate builds the schema (see application.properties: defer-datasource-initialization).
-- Demo passwords: plain text is "password" for both customer and admin (BCrypt via Spring-compatible hash).
-- Admin login also requires security key: admin-secret-key

INSERT INTO customer (name, email, password, address, phone, profile_pic, signup_date, last_login_date) VALUES
('Demo User', 'user@shopkart.local', '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG', '1 Demo Street, Sample City', 9876543210, NULL, CURRENT_TIMESTAMP, NULL);

INSERT INTO shop_admin (username, password, email, security_key) VALUES
('admin', '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG', 'admin@shopkart.local', 'admin-secret-key');

INSERT INTO product (name, category, brand, price, image, stock, discount) VALUES
('Wireless Headphones', 'Electronics', 'SoundMax', 2499.00, 'headphone.jpg', 40, 10.0),
('Stainless Steel Bottle', 'Home', 'HydroLife', 799.00, 'water-bottle.jpg', 120, 0.0),
('Running Shoes', 'Fashion', 'Stride', 3499.00, 'shoes.jpg', 25, 15.0),
('Dove Shampoo', 'Personal Care', 'Dove', 299.00, 'dove shampoo.jpg', 80, 5.0),
('iPhone 16', 'Electronics', 'Apple', 79999.00, 'iphone16.jpg', 12, 0.0),
('Laptop', 'Electronics', 'TechPro', 54999.00, 'laptop.jpg', 18, 8.0),
('Gel Pen Set', 'Stationery', 'WriteWell', 149.00, 'pen.jpg', 200, 0.0),
('Cotton Shirt', 'Fashion', 'UrbanFit', 1299.00, 'shirt.jpg', 45, 12.0),
('Leather Wallet', 'Accessories', 'Crafted', 899.00, 'wallet.jpg', 60, 0.0);
