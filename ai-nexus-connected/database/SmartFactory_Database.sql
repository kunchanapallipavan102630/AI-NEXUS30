CREATE TABLE Roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    description VARCHAR(255)
);
CREATE TABLE Factories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    factory_name VARCHAR(150) NOT NULL,
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    contact_person VARCHAR(100)
);
CREATE TABLE Users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password VARCHAR(255) NOT NULL,
    role_id INT,
    factory_id INT,
    profile_image VARCHAR(255),
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (role_id) REFERENCES Roles(id),
    FOREIGN KEY (factory_id) REFERENCES Factories(id)
);
CREATE TABLE User_Sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    login_time DATETIME,
    logout_time DATETIME,
    ip_address VARCHAR(45),

    FOREIGN KEY (user_id) REFERENCES Users(id)
);
CREATE TABLE Machines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_name VARCHAR(150) NOT NULL,
    machine_code VARCHAR(50) UNIQUE NOT NULL,
    machine_type VARCHAR(100),
    factory_id INT NOT NULL,
    installation_date DATE,
    status VARCHAR(30) DEFAULT 'Active',

    FOREIGN KEY (factory_id) REFERENCES Factories(id)
);
CREATE TABLE Sensors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    sensor_name VARCHAR(100) NOT NULL,
    sensor_type VARCHAR(100),
    unit VARCHAR(30),

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);
CREATE TABLE Sensor_Readings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sensor_id INT NOT NULL,
    temperature DECIMAL(10,2),
    pressure DECIMAL(10,2),
    vibration DECIMAL(10,2),
    humidity DECIMAL(10,2),
    voltage DECIMAL(10,2),
    current DECIMAL(10,2),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sensor_id) REFERENCES Sensors(id)
);
CREATE TABLE Machine_Health (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    health_score DECIMAL(5,2),
    prediction VARCHAR(100),
    failure_probability DECIMAL(5,2),

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);
CREATE TABLE Maintenance_Requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    issue TEXT NOT NULL,
    priority VARCHAR(20) DEFAULT 'Medium',
    status VARCHAR(30) DEFAULT 'Pending',
    assigned_engineer INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (machine_id) REFERENCES Machines(id),
    FOREIGN KEY (assigned_engineer) REFERENCES Users(id)
);
CREATE TABLE Maintenance_Schedule (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    schedule_date DATE NOT NULL,
    maintenance_type VARCHAR(100),

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);
CREATE TABLE Maintenance_History (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    maintenance_date DATE NOT NULL,
    work_done TEXT,
    cost DECIMAL(10,2),

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);
CREATE TABLE Operators (
    id INT AUTO_INCREMENT PRIMARY KEY,
    operator_name VARCHAR(100) NOT NULL,
    shift VARCHAR(50),
    contact VARCHAR(20)
);CREATE TABLE Production (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    operator_id INT,
    shift VARCHAR(50),
    production_count INT DEFAULT 0,
    target INT DEFAULT 0,
    downtime DECIMAL(10,2) DEFAULT 0,
    efficiency DECIMAL(5,2),

    FOREIGN KEY (machine_id) REFERENCES Machines(id),
    FOREIGN KEY (operator_id) REFERENCES Operators(id)
);CREATE TABLE Products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INT,
    supplier_id INT,
    sku VARCHAR(100) UNIQUE,
    barcode VARCHAR(100),
    qr_code VARCHAR(255),
    quantity INT DEFAULT 0,
    unit_price DECIMAL(10,2)
);CREATE TABLE Product_Images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    image_path VARCHAR(255) NOT NULL,
    uploaded_by INT,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (product_id) REFERENCES Products(id),
    FOREIGN KEY (uploaded_by) REFERENCES Users(id)
);CREATE TABLE Defect_Results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    image_id INT NOT NULL,
    defect_type VARCHAR(100),
    confidence DECIMAL(5,2),
    result VARCHAR(50),
    inspection_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (image_id) REFERENCES Product_Images(id)
);
CREATE TABLE Categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);
CREATE TABLE Suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    email VARCHAR(150),
    phone VARCHAR(20)
);ALTER TABLE Products
ADD CONSTRAINT fk_product_category
FOREIGN KEY (category_id) REFERENCES Categories(id);

ALTER TABLE Products
ADD CONSTRAINT fk_product_supplier
FOREIGN KEY (supplier_id) REFERENCES Suppliers(id);
CREATE TABLE Inventory (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    warehouse_location VARCHAR(150),
    stock_quantity INT DEFAULT 0,

    FOREIGN KEY (product_id) REFERENCES Products(id)
);
CREATE TABLE Stock_Movement (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    movement_type VARCHAR(30) NOT NULL,
    quantity INT NOT NULL,
    date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (product_id) REFERENCES Products(id)
);
CREATE TABLE Energy_Usage (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    voltage DECIMAL(10,2),
    current DECIMAL(10,2),
    power DECIMAL(10,2),
    energy DECIMAL(10,2),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);
CREATE TABLE Energy_Recommendations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    recommendation TEXT,
    expected_savings DECIMAL(10,2),

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);CREATE TABLE Factory_Layout (
    id INT AUTO_INCREMENT PRIMARY KEY,
    factory_id INT NOT NULL,
    layout_file VARCHAR(255),

    FOREIGN KEY (factory_id) REFERENCES Factories(id)
);
CREATE TABLE Digital_Machines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    machine_id INT NOT NULL,
    x_position DECIMAL(10,2),
    y_position DECIMAL(10,2),
    status VARCHAR(30) DEFAULT 'Active',

    FOREIGN KEY (machine_id) REFERENCES Machines(id)
);
CREATE TABLE Reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    report_type VARCHAR(100) NOT NULL,
    generated_by INT,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_path VARCHAR(255),

    FOREIGN KEY (generated_by) REFERENCES Users(id)
);
CREATE TABLE Notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    message TEXT,
    type VARCHAR(50),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES Users(id)
);
CREATE TABLE Analytics_Logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    module VARCHAR(100),
    event VARCHAR(255),
    user_id INT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES Users(id)
);

INSERT INTO Roles (role_name, description)
VALUES
('Admin', 'Full system administrator'),
('Manager', 'Factory and production manager'),
('Engineer', 'Maintenance and machine engineer'),
('Operator', 'Machine operator');
INSERT INTO Factories
(factory_name, address, city, state, country, contact_person)
VALUES
(
    'SmartTech Manufacturing Plant',
    'Industrial Area, Phase 1',
    'Hyderabad',
    'Telangana',
    'India',
    'Rajesh Kumar'
);

INSERT INTO Users
(full_name, email, phone, password, role_id, factory_id, status)
VALUES
(
    'Admin User',
    'admin@smarttech.com',
    '9876543210',
    'admin123',
    1,
    1,
    'Active'
),
(
    'Rajesh Kumar',
    'manager@smarttech.com',
    '9876543211',
    'manager123',
    2,
    1,
    'Active'
),
(
    'Arun Engineer',
    'engineer@smarttech.com',
    '9876543212',
    'engineer123',
    3,
    1,
    'Active'
),
(
    'Suresh Operator',
    'operator@smarttech.com',
    '9876543213',
    'operator123'
    ,4,
    1,
    'Active'
);




INSERT INTO Operators
(operator_name, shift, contact)
VALUES
('Suresh Kumar', 'Morning', '9876500011'),
('Ravi Teja', 'Evening', '9876500012');

INSERT INTO Machines
(machine_name, machine_code, machine_type, factory_id, installation_date, status)
VALUES
('CNC Machine 01', 'CNC001', 'CNC', 1, '2025-06-15', 'Active'),
('Lathe Machine 01', 'LAT001', 'Lathe', 1, '2025-07-20', 'Active'),
('Drilling Machine 01', 'DRL001', 'Drilling', 1, '2025-08-10', 'Active');



INSERT INTO Sensors
(machine_id, sensor_name, sensor_type, unit)
VALUES
(1, 'Temperature Sensor', 'Temperature', '°C'),
(1, 'Pressure Sensor', 'Pressure', 'bar'),
(1, 'Vibration Sensor', 'Vibration', 'mm/s'),

(2, 'Temperature Sensor', 'Temperature', '°C'),
(2, 'Vibration Sensor', 'Vibration', 'mm/s'),

(3, 'Temperature Sensor', 'Temperature', '°C'),
(3, 'Humidity Sensor', 'Humidity', '%');


INSERT INTO Sensor_Readings
(sensor_id, temperature, pressure, vibration, humidity, voltage, current)
VALUES
(1, 72.5, 3.2, 1.8, 45.0, 230.0, 5.2),
(2, 3.1, 3.5, 1.5, 44.0, 230.0, 5.0),
(3, 70.2, 3.0, 2.4, 46.0, 230.0, 5.5),

(4, 68.4, 2.8, 1.2, 42.0, 220.0, 4.8),
(5, 69.7, 2.9, 2.1, 43.0, 220.0, 4.9),

(6, 65.3, 2.5, 1.4, 50.0, 220.0, 4.2),
(7, 64.8, 2.4, 1.3, 52.0, 220.0, 4.1);


INSERT INTO Machine_Health
(machine_id, health_score, prediction, failure_probability)
VALUES
(1, 87.50, 'Healthy', 8.50),
(2, 74.20, 'Needs Attention', 24.30),
(3, 91.80, 'Healthy', 5.20);


INSERT INTO Maintenance_Requests
(machine_id, issue, priority, status, assigned_engineer)
VALUES
(2, 'High vibration detected during operation', 'High', 'Pending', 3),
(1, 'Routine temperature inspection required', 'Medium', 'Pending', 3);


INSERT INTO Maintenance_Schedule
(machine_id, schedule_date, maintenance_type)
VALUES
(2, '2026-08-05', 'Vibration Inspection'),
(1, '2026-08-10', 'Routine Maintenance'),
(3, '2026-08-15', 'Preventive Maintenance');
INSERT INTO Maintenance_History
(machine_id, maintenance_date, work_done, cost)
VALUES
(1, '2026-07-10', 'Temperature sensor inspected and cleaned', 1500.00),
(2, '2026-07-15', 'Vibration issue inspected and alignment adjusted', 3500.00),
(3, '2026-07-20', 'Preventive maintenance completed', 2200.00);

INSERT INTO Production
(machine_id, operator_id, shift, production_count, target, downtime, efficiency)
VALUES
(1, 1, 'Morning', 480, 500, 25.5, 96.00),
(2, 2, 'Evening', 410, 450, 40.0, 91.11),
(3, 1, 'Morning', 520, 500, 15.0, 104.00);


INSERT INTO Categories (category_name)
VALUES
('Machine Components'),
('Electrical Parts'),
('Raw Materials');
INSERT INTO Suppliers
(supplier_name, email, phone)
VALUES
('ABC Industrial Supplies', 'abc@supplies.com', '9876000011'),
('XYZ Engineering Materials', 'xyz@materials.com', '9876000012');
INSERT INTO Products
(product_name, category_id, supplier_id, sku, barcode, qr_code, quantity, unit_price)
VALUES
('Steel Component A', 1, 1, 'STL-A001', '890100000001', 'QR-STL-A001', 500, 250.00),
('Machine Gear B', 1, 1, 'GEAR-B001', '890100000002', 'QR-GEAR-B001', 250, 450.00);
INSERT INTO Inventory
(product_id, warehouse_location, stock_quantity)
VALUES
(1, 'Warehouse A - Rack 01', 500),
(2, 'Warehouse A - Rack 02', 250);

INSERT INTO Stock_Movement
(product_id, movement_type, quantity)
VALUES
(1, 'IN', 500),
(2, 'IN', 250),
(1, 'OUT', 50);
INSERT INTO Product_Images
(product_id, image_path, uploaded_by)
VALUES
(1, '/images/steel_component_001.jpg', 3),
(2, '/images/machine_gear_001.jpg', 3);
INSERT INTO Defect_Results
(image_id, defect_type, confidence, result)
VALUES
(1, 'Surface Crack', 94.50, 'Defective'),
(2, 'No Defect', 98.20, 'Pass');
INSERT INTO Energy_Usage
(machine_id, voltage, current, power, energy)
VALUES
(1, 230.00, 5.20, 1196.00, 42.50),
(2, 220.00, 4.80, 1056.00, 38.20),
(3, 220.00, 4.20, 924.00, 31.70);
INSERT INTO Energy_Recommendations
(machine_id, recommendation, expected_savings)
VALUES
(1, 'Optimize operating schedule during low-demand hours', 8.50),
(2, 'Reduce idle running time', 6.20),
(3, 'Use energy-efficient operating mode', 5.80);
INSERT INTO Factory_Layout
(factory_id, layout_file)
VALUES
(1, '/layouts/smart_factory_layout.json');

INSERT INTO Digital_Machines
(machine_id, x_position, y_position, status)
VALUES
(1, 120.50, 80.00, 'Active'),
(2, 250.00, 120.50, 'Active'),
(3, 380.25, 200.00, 'Active');

INSERT INTO Reports
(report_type, generated_by, file_path)
VALUES
('Production Report', 2, '/reports/production_report.pdf'),
('Maintenance Report', 2, '/reports/maintenance_report.pdf'),
('Energy Report', 2, '/reports/energy_report.pdf');
INSERT INTO Notifications
(user_id, title, message, type, is_read)
VALUES
(2, 'Maintenance Alert', 'Lathe Machine requires maintenance.', 'Maintenance', FALSE),
(3, 'High Priority Request', 'New high-priority maintenance request assigned.', 'Maintenance', FALSE),
(1, 'Daily Production Report', 'Daily production report is ready.', 'Report', TRUE);
INSERT INTO Analytics_Logs
(module, event, user_id)
VALUES
('Production', 'Production report viewed', 2),
('Maintenance', 'Maintenance request created', 3),
('Energy', 'Energy recommendation generated', 2),
('Defect Detection', 'Product inspection completed', 3);


