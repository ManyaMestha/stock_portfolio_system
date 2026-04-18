CREATE DATABASE stock_portfolio;
USE stock_portfolio;

CREATE TABLE sector (
    sector_id INT AUTO_INCREMENT PRIMARY KEY,
    sector_name VARCHAR(50) UNIQUE NOT NULL,
    market_cap VARCHAR(50),
    category VARCHAR(50),
    risk_level VARCHAR(20),
    growth_rate DECIMAL(5,2)
);

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    balance DECIMAL(12,2) NOT NULL CHECK (balance >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stocks (
    stock_id INT AUTO_INCREMENT PRIMARY KEY,
    stock_symbol VARCHAR(10) UNIQUE NOT NULL,
    company_name VARCHAR(100) NOT NULL,
    current_price DECIMAL(10,2) NOT NULL CHECK (current_price > 0),
    sector_id INT,
    FOREIGN KEY (sector_id) REFERENCES sector(sector_id)
);

CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    stock_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    price DECIMAL(10,2) NOT NULL,
    transaction_type ENUM('BUY', 'SELL') NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (stock_id) REFERENCES stocks(stock_id)
);

CREATE TABLE portfolio (
    portfolio_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    stock_id INT,
    total_quantity INT DEFAULT 0,
    avg_price DECIMAL(10,2) DEFAULT 0,
    UNIQUE(user_id, stock_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (stock_id) REFERENCES stocks(stock_id)
);

CREATE TABLE stock_price_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    stock_id INT,
    price DECIMAL(10,2),
    price_date DATE,
    FOREIGN KEY (stock_id) REFERENCES stocks(stock_id)
);

INSERT INTO sector (sector_name, market_cap, category, risk_level, growth_rate)
 VALUES ('Technology', '4.1T', 'Equity', 'High', 15.8),
		('Finance', '2.9T', 'Equity', 'Medium', 9.2),
		('Healthcare', '2.1T', 'Equity', 'Medium', 8.5),
		('Energy', '1.7T', 'Commodity', 'High', 7.1),
		('Consumer Goods', '1.4T', 'Equity', 'Low', 6.4),
		('Automotive', '1.1T', 'Equity', 'High', 13.5),
		('Telecom', '850B', 'Equity', 'Medium', 5.9),
		('Pharmaceutical', '1.3T', 'Equity', 'High', 11.2);
        
INSERT INTO stocks (stock_symbol, company_name, current_price, sector_id) 
VALUES ('AAPL', 'Apple Inc.', 226.84, 1),
		('MSFT', 'Microsoft', 425.50, 1),
        ('GOOGL', 'Alphabet Inc.', 165.20, 1),
        ('NVDA', 'NVIDIA Corp.', 138.25, 1),
        ('JPM', 'JPMorgan Chase', 212.35, 2),
        ('BAC', 'Bank of America', 41.85, 2),
        ('JNJ', 'Johnson & Johnson', 148.90, 3),
        ('PFE', 'Pfizer', 26.75, 3),
        ('XOM', 'Exxon Mobil', 115.40, 4),
        ('CVX', 'Chevron', 148.20, 4),
        ('PG', 'Procter & Gamble', 168.75, 5),
        ('TSLA', 'Tesla Inc.', 248.50, 6),
        ('AMZN', 'Amazon.com', 189.50, 1),
        ('META', 'Meta Platforms', 582.80, 1),
        ('HDFCBANK', 'HDFC Bank', 1725.60, 2),
        ('RELIANCE', 'Reliance Industries', 2480.75, 4);
        
INSERT INTO users (name, email, password, balance, created_at) 
VALUES ('Rahul Sharma', 'rahul.sharma@email.com', 'pass123', 48500.75, '2024-11-15'),
		('Priya Patel', 'priya.patel@email.com', 'pass123', 1250.00, '2025-01-20'),
        ('Amit Kumar', 'amit.kumar@email.com', 'pass123', 87500.00, '2024-08-10'),
        ('Sneha Gupta', 'sneha.gupta@email.com', 'pass123', 320.50, '2025-03-05'),
        ('Vikram Singh', 'vikram.singh@email.com', 'pass123', 12500.00, '2024-12-01'),
        ('Neha Reddy', 'neha.reddy@email.com', 'pass123', 0.00, '2025-02-10');


INSERT INTO transactions (user_id, stock_id, quantity, price, transaction_type, transaction_date) 
VALUES (1, 1, 100, 198.50, 'BUY', '2025-01-10'),
		(1, 1, 20, 225.00, 'SELL', '2025-03-15'),
		(1, 12, 50, 220.00, 'BUY', '2025-02-05'), 
		(1, 13, 25, 165.00, 'BUY', '2025-02-20'),
		(2, 4, 60, 105.00, 'BUY', '2025-03-01'),
		(2, 12, 15, 255.00, 'BUY', '2025-03-20'),
		(3, 14, 150, 520.00, 'BUY', '2024-12-15'),
		(3, 14, 30, 610.00, 'SELL', '2025-04-01'),
		(3, 2, 90, 380.00, 'BUY', '2025-01-05'),
		(4, 9, 10, 112.00, 'BUY', '2025-03-10'),
		(4, 3, 8, 158.00, 'BUY', '2025-03-15'),
		(5, 15, 40, 1680.00, 'BUY', '2025-01-25'),
		(5, 16, 15, 2350.00, 'BUY', '2025-02-10'),
		(5, 6, 50, 39.50, 'BUY', '2025-02-15'); 
        
INSERT INTO stock_price_history (stock_id, price, price_date)
 VALUES (1, 210.50, '2025-04-05'),
		(1, 215.80, '2025-04-06'),
		(1, 218.40, '2025-04-07'),
		(1, 222.10, '2025-04-08'),
		(1, 224.90, '2025-04-09'),
		(1, 223.70, '2025-04-10'),
		(1, 226.84, '2025-04-11'),
		(4, 98.50, '2025-04-05'),
		(4, 110.20, '2025-04-06'),
		(4, 125.80, '2025-04-07'),
		(4, 132.40, '2025-04-08'),
		(4, 129.90, '2025-04-09'),
		(4, 135.60, '2025-04-10'),
		(4, 138.25, '2025-04-11'),
		(12, 230.00, '2025-04-05'),
		(12, 245.50, '2025-04-06'),
		(12, 255.80, '2025-04-07'),
		(12, 240.10, '2025-04-08'),
		(12, 260.40, '2025-04-09'),
		(12, 252.70, '2025-04-10'),
		(12, 248.50, '2025-04-11'),
		(14, 550.00, '2025-04-05'),
		(14, 565.00, '2025-04-06'),
		(14, 570.00, '2025-04-07'),
		(14, 575.00, '2025-04-08'),
		(14, 580.00, '2025-04-09'),
		(14, 578.00, '2025-04-10'),
		(14, 582.80, '2025-04-11');
 
SELECT COUNT(*) FROM sector;
SELECT COUNT(*) FROM stocks;
SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM transactions;
SELECT COUNT(*) FROM stock_price_history;