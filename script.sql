CREATE TABLE customer (
  customer_id SERIAL PRIMARY KEY,
  first_name VARCHAR(30) NOT NULL,
  last_name VARCHAR(30) NOT NULL,
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(20) UNIQUE,
  gender VARCHAR(1),
  city VARCHAR(50),
  address VARCHAR(255)
);

CREATE TABLE salon (
  salon_id SERIAL PRIMARY KEY,
  city VARCHAR(50) NOT NULL,
  address VARCHAR(255) NOT NULL,
  phone VARCHAR(20)
);

CREATE TABLE service (
  service_id SERIAL PRIMARY KEY,
  service_type VARCHAR(100) NOT NULL,
  duration INT NOT NULL,
  description VARCHAR(255)
);

CREATE TABLE service_package (
  package_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  price REAL NOT NULL,
  duration INT NOT NULL,
  brand VARCHAR(100),
  materials VARCHAR(255)
);

CREATE TABLE specialization (
  specialization_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

CREATE TABLE employee (
  employee_id SERIAL PRIMARY KEY,
  salon_id INT,
  first_name VARCHAR(30) NOT NULL,
  last_name VARCHAR(30) NOT NULL,
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(20) UNIQUE,
  role VARCHAR(20) NOT NULL,
  rating REAL,
  experience INT,
  CONSTRAINT fk_employee_salon
    FOREIGN KEY (salon_id) REFERENCES salon(salon_id)
);

CREATE TABLE appointment (
  appointment_id SERIAL PRIMARY KEY,
  customer_id INT,
  salon_id INT,
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  status VARCHAR(50) NOT NULL,
  total_price REAL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointment_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
  CONSTRAINT fk_appointment_salon
    FOREIGN KEY (salon_id) REFERENCES salon(salon_id)
);

CREATE TABLE package_service (
  package_id INT,
  service_id INT,
  PRIMARY KEY (package_id, service_id),
  CONSTRAINT fk_package_service_package
    FOREIGN KEY (package_id) REFERENCES service_package(package_id),
  CONSTRAINT fk_package_service_service
    FOREIGN KEY (service_id) REFERENCES service(service_id)
);

CREATE TABLE discount (
  discount_id SERIAL PRIMARY KEY,
  package_id INT,
  discount_type VARCHAR(50) NOT NULL,
  amount REAL NOT NULL,
  start_date DATE,
  end_date DATE,
  CONSTRAINT fk_discount_package
    FOREIGN KEY (package_id) REFERENCES service_package(package_id)
);

CREATE TABLE portfolio (
  portfolio_id SERIAL PRIMARY KEY,
  employee_id INT,
  url VARCHAR(255) NOT NULL,
  description VARCHAR(255) NOT NULL,
  CONSTRAINT fk_portfolio_employee
    FOREIGN KEY (employee_id) REFERENCES employee(employee_id)
);

CREATE TABLE employee_specialization (
  employee_id INT,
  specialization_id INT,
  PRIMARY KEY (employee_id, specialization_id),
  CONSTRAINT fk_employee_specialization_employee
    FOREIGN KEY (employee_id) REFERENCES employee(employee_id),
  CONSTRAINT fk_employee_specialization_specialization
    FOREIGN KEY (specialization_id) REFERENCES specialization(specialization_id)
);

CREATE TABLE appointment_service (
  appointment_id INT,
  service_id INT,
  PRIMARY KEY (appointment_id, service_id),
  CONSTRAINT fk_app_svc_appointment
    FOREIGN KEY (appointment_id) REFERENCES appointment(appointment_id),
  CONSTRAINT fk_app_svc_service
    FOREIGN KEY (service_id) REFERENCES service(service_id)
);

CREATE TABLE appointment_employee (
  appointment_id INT,
  employee_id INT,
  PRIMARY KEY (appointment_id, employee_id),
  CONSTRAINT fk_app_emp_appointment
    FOREIGN KEY (appointment_id) REFERENCES appointment(appointment_id),
  CONSTRAINT fk_app_emp_employee
    FOREIGN KEY (employee_id) REFERENCES employee(employee_id)
);

-- ######################## --

ALTER TABLE appointment
ADD COLUMN notes TEXT;

ALTER TABLE employee
ADD CONSTRAINT chk_rating CHECK (rating >= 0 AND rating <= 5);

ALTER TABLE employee
ALTER COLUMN experience SET NOT NULL;

ALTER TABLE customer
ADD COLUMN date_registered DATE DEFAULT CURRENT_DATE;

ALTER TABLE salon
RENAME COLUMN phone TO contact_phone;

ALTER TABLE service_package
ADD CONSTRAINT chk_price_positive CHECK (price > 0);

ALTER TABLE employee
ADD COLUMN salary REAL;

ALTER TABLE employee
ADD CONSTRAINT chk_salary_positive CHECK (salary > 0);

ALTER TABLE customer
ALTER COLUMN email SET NOT NULL;

ALTER TABLE employee
ALTER COLUMN role TYPE VARCHAR(30);

-- ######################## --

ALTER TABLE appointment
DROP COLUMN notes;

ALTER TABLE employee
DROP CONSTRAINT chk_rating;

ALTER TABLE employee
ALTER COLUMN experience DROP NOT NULL;

ALTER TABLE customer
DROP COLUMN date_registered;

ALTER TABLE salon
RENAME COLUMN contact_phone TO phone;

ALTER TABLE service_package
DROP CONSTRAINT chk_price_positive;

ALTER TABLE employee
DROP CONSTRAINT chk_salary_positive;

ALTER TABLE employee
DROP COLUMN salary;

ALTER TABLE customer
ALTER COLUMN email DROP NOT NULL;

ALTER TABLE employee
ALTER COLUMN role TYPE VARCHAR(20);

-- ######################## --

CREATE ROLE client_role;
CREATE ROLE master_role;
CREATE ROLE manager_role;

GRANT SELECT ON
  salon,
  service,
  service_package,
  employee, portfolio,
  specialization,
  customer
TO client_role;
GRANT SELECT, INSERT ON appointment TO client_role;
GRANT USAGE ON SEQUENCE appointment_appointment_id_seq TO client_role;

GRANT SELECT ON
  appointment,
  customer,
  salon,
  service,
  service_package,
  employee,
  specialization
TO master_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON portfolio TO master_role;
GRANT USAGE ON SEQUENCE portfolio_portfolio_id_seq TO master_role;
GRANT UPDATE ON appointment TO master_role;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO manager_role;
GRANT INSERT, UPDATE, DELETE ON
  appointment,
  employee,
  discount,
  service_package,
  service,
  portfolio
TO manager_role;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO manager_role;

-- ######################## --

CREATE USER client_user WITH LOGIN PASSWORD 'ClientPass123';
GRANT client_role TO client_user;

CREATE USER master_user WITH LOGIN PASSWORD 'MasterPass456';
GRANT master_role TO master_user;

CREATE USER manager_user WITH LOGIN PASSWORD 'ManagerPass789';
GRANT manager_role TO manager_user;