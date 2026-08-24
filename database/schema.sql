-- Barangay Information System - Database Schema
-- Designed for MySQL 8.0+ / MariaDB 10.4+
-- Migration ready from LocalStorage demo

CREATE DATABASE IF NOT EXISTS barangay_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE barangay_db;

-- Barangay Info Settings
CREATE TABLE barangay_info (
    id INT AUTO_INCREMENT PRIMARY KEY,
    barangay_name VARCHAR(255) NOT NULL DEFAULT 'Barangay San Isidro',
    municipality VARCHAR(255) NOT NULL DEFAULT 'Municipality of Example',
    province VARCHAR(255) NOT NULL DEFAULT 'Province of Example',
    region VARCHAR(255) DEFAULT 'Region III',
    contact_number VARCHAR(50),
    email VARCHAR(255),
    logo_path VARCHAR(255),
    captain_name VARCHAR(255) NOT NULL DEFAULT 'Hon. Juan Dela Cruz',
    captain_signature_path VARCHAR(255),
    seal_path VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Users / Staff Accounts
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    role ENUM('admin','captain','secretary','treasurer','kagawad','staff') DEFAULT 'staff',
    email VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Puroks / Zones
CREATE TABLE puroks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    leader_name VARCHAR(255)
);

-- Households
CREATE TABLE households (
    id INT AUTO_INCREMENT PRIMARY KEY,
    household_no VARCHAR(50) UNIQUE NOT NULL,
    purok_id INT,
    address TEXT NOT NULL,
    house_type ENUM('owned','rented','shared','informal') DEFAULT 'owned',
    head_resident_id INT NULL,
    total_members INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (purok_id) REFERENCES puroks(id) ON DELETE SET NULL
);

-- Residents - Core Table
CREATE TABLE residents (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resident_id VARCHAR(20) UNIQUE NOT NULL, -- BIS-2026-0001
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    suffix VARCHAR(20),
    nickname VARCHAR(100),
    birth_date DATE NOT NULL,
    birth_place VARCHAR(255),
    age INT,
    gender ENUM('Male','Female','Other') NOT NULL,
    civil_status ENUM('Single','Married','Widowed','Separated','Divorced') NOT NULL,
    nationality VARCHAR(100) DEFAULT 'Filipino',
    religion VARCHAR(100),
    occupation VARCHAR(100),
    contact_number VARCHAR(50),
    email VARCHAR(255),
    purok_id INT,
    household_id INT,
    address TEXT,
    is_voter BOOLEAN DEFAULT FALSE,
    is_pwd BOOLEAN DEFAULT FALSE,
    pwd_details VARCHAR(255),
    is_senior BOOLEAN DEFAULT FALSE,
    is_4ps BOOLEAN DEFAULT FALSE,
    is_single_parent BOOLEAN DEFAULT FALSE,
    educational_attainment VARCHAR(100),
    blood_type VARCHAR(10),
    emergency_contact_name VARCHAR(255),
    emergency_contact_number VARCHAR(50),
    emergency_contact_relationship VARCHAR(100),
    photo_path VARCHAR(255),
    status ENUM('active','inactive','deceased','moved') DEFAULT 'active',
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (purok_id) REFERENCES puroks(id) ON DELETE SET NULL,
    FOREIGN KEY (household_id) REFERENCES households(id) ON DELETE SET NULL
);

-- Barangay Officials
CREATE TABLE officials (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resident_id INT NULL,
    full_name VARCHAR(255) NOT NULL,
    position VARCHAR(100) NOT NULL, -- Barangay Captain, Kagawad, Secretary, etc
    committee VARCHAR(255),
    term_start DATE,
    term_end DATE,
    contact_number VARCHAR(50),
    photo_path VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    order_no INT DEFAULT 0,
    FOREIGN KEY (resident_id) REFERENCES residents(id) ON DELETE SET NULL
);

-- Certificate Types
CREATE TABLE certificate_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    fee DECIMAL(10,2) DEFAULT 0.00,
    validity_days INT DEFAULT 180,
    template TEXT
);

INSERT INTO certificate_types (name, description, fee) VALUES
('Barangay Clearance', 'For employment, business, and other legal purposes', 50.00),
('Certificate of Residency', 'Proof of residency in the barangay', 30.00),
('Certificate of Indigency', 'For financial assistance and scholarship', 0.00),
('Certificate of Good Moral Character', 'Proof of good moral standing', 30.00),
('Business Clearance', 'For business permit application', 100.00);

-- Certificate Issuance Log
CREATE TABLE certificates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    certificate_no VARCHAR(50) UNIQUE NOT NULL,
    resident_id INT NOT NULL,
    certificate_type_id INT NOT NULL,
    purpose TEXT NOT NULL,
    business_name VARCHAR(255) NULL,
    business_address TEXT NULL,
    issued_date DATE NOT NULL,
    valid_until DATE,
    issued_by INT,
    status ENUM('issued','claimed','cancelled') DEFAULT 'issued',
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (resident_id) REFERENCES residents(id),
    FOREIGN KEY (certificate_type_id) REFERENCES certificate_types(id),
    FOREIGN KEY (issued_by) REFERENCES users(id)
);

-- Blotter / Incident Reports
CREATE TABLE blotters (
    id INT AUTO_INCREMENT PRIMARY KEY,
    blotter_no VARCHAR(50) UNIQUE NOT NULL,
    complainant_name VARCHAR(255) NOT NULL,
    complainant_address TEXT,
    complainant_contact VARCHAR(50),
    respondent_name VARCHAR(255) NOT NULL,
    respondent_address TEXT,
    respondent_contact VARCHAR(50),
    incident_type VARCHAR(100) NOT NULL, -- Theft, Physical Injury, etc
    incident_date DATETIME NOT NULL,
    incident_location TEXT NOT NULL,
    narrative TEXT NOT NULL,
    action_taken TEXT,
    status ENUM('pending','mediation','settled','endorsed','dismissed','blotter_only') DEFAULT 'pending',
    reported_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (reported_by) REFERENCES users(id)
);

-- Announcements
CREATE TABLE announcements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    type ENUM('general','emergency','event') DEFAULT 'general',
    posted_by INT,
    is_published BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (posted_by) REFERENCES users(id)
);

-- Audit Logs for Data Privacy Compliance
CREATE TABLE audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(50) NOT NULL, -- CREATE, UPDATE, DELETE, VIEW, PRINT
    table_name VARCHAR(100),
    record_id INT,
    details TEXT,
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Initial Data
INSERT INTO puroks (name, description) VALUES
('Purok 1', 'Zone 1 - Central'),
('Purok 2', 'Zone 2 - North'),
('Purok 3', 'Zone 3 - South'),
('Purok 4', 'Zone 4 - East'),
('Purok 5', 'Zone 5 - West'),
('Purok 6', 'Zone 6 - Riverside'),
('Purok 7', 'Zone 7 - Upland');

INSERT INTO barangay_info (barangay_name, municipality, province, captain_name, contact_number) VALUES
('Barangay San Isidro', 'Municipality of San Jose', 'Province of Nueva Ecija', 'Hon. Juan Dela Cruz', '0912-345-6789');

-- Default Admin (password: admin123 - hash with bcrypt in production)
INSERT INTO users (username, password_hash, full_name, role) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System Administrator', 'admin'),
('captain', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Hon. Juan Dela Cruz', 'captain'),
('secretary', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Maria Santos', 'secretary');

-- Sample Officials
INSERT INTO officials (full_name, position, committee, term_start, term_end, order_no) VALUES
('Hon. Juan Dela Cruz', 'Barangay Captain', 'Overall', '2023-11-01', '2025-10-31', 1),
('Hon. Pedro Reyes', 'Kagawad', 'Peace and Order', '2023-11-01', '2025-10-31', 2),
('Hon. Maria Santos', 'Kagawad', 'Health and Sanitation', '2023-11-01', '2025-10-31', 3),
('Hon. Jose Garcia', 'Kagawad', 'Infrastructure', '2023-11-01', '2025-10-31', 4),
('Hon. Ana Lopez', 'Kagawad', 'Education', '2023-11-01', '2025-10-31', 5),
('Hon. Carlo Mendoza', 'Kagawad', 'Budget and Finance', '2023-11-01', '2025-10-31', 6),
('Hon. Teresa Cruz', 'Kagawad', 'Agriculture', '2023-11-01', '2025-10-31', 7),
('Hon. Roberto Lim', 'Kagawad', 'Youth and Sports', '2023-11-01', '2025-10-31', 8),
('Maria Clara Dizon', 'Barangay Secretary', '', '2023-11-01', '2025-10-31', 9),
('Josefina Ramos', 'Barangay Treasurer', '', '2023-11-01', '2025-10-31', 10),
('SK Chairman Example', 'SK Chairman', 'Youth Affairs', '2023-11-01', '2025-10-31', 11);
