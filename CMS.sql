
CREATE DATABASE IF NOT EXISTS CMS;

USE CMS;

-- 1. COURSES TABLE
CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(150) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    total_planned_hours DECIMAL(8,2),
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE'
);

INSERT INTO courses
(course_name, description, start_date, end_date, total_planned_hours, status)
VALUES
('Java Programming', 'Learn Java programming from basics', '2026-12-01', '2027-02-28', 120, 'ACTIVE'),
('Python Programming', 'Learn Python programming', '2026-12-10', '2027-03-10', 100, 'ACTIVE'),
('Web Development', 'HTML CSS JavaScript and Node.js', '2027-01-01', '2027-03-30', 150, 'ACTIVE'),
('Database Engineering', 'Learn SQL and database management', '2027-01-05', '2027-03-15', 90, 'ACTIVE');


-- 2. MODULES TABLE
CREATE TABLE modules (
    module_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_name VARCHAR(150) NOT NULL,
    description TEXT,
    planned_hours DECIMAL(8,2),
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',

    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO modules
(course_id, module_name, description, planned_hours, status)
VALUES
(1, 'Java Basics', 'Introduction to Java', 30, 'ACTIVE'),
(1, 'OOP Concepts', 'Classes and Objects', 40, 'ACTIVE'),
(2, 'Python Basics', 'Introduction to Python', 25, 'ACTIVE'),
(2, 'Python Functions', 'Functions and Modules', 30, 'ACTIVE'),
(3, 'HTML and CSS', 'Frontend development basics', 40, 'ACTIVE'),
(4, 'SQL Basics', 'Introduction to SQL queries', 30, 'ACTIVE');


-- 3. USERS TABLE
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    designation VARCHAR(100),
    role ENUM('ADMIN', 'STAFF') DEFAULT 'STAFF',
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE'
);

INSERT INTO users
(name, email, password, phone, designation, role, status)
VALUES
('Rahul Patil', 'rahul@gmail.com', 'rahul123', '9876543210', 'Manager', 'ADMIN', 'ACTIVE'),
('Amit Sharma', 'amit@gmail.com', 'amit123', '9876543211', 'Java Trainer', 'STAFF', 'ACTIVE'),
('Priya Joshi', 'priya@gmail.com', 'priya123', '9876543212', 'Python Trainer', 'STAFF', 'ACTIVE'),
('Sneha More', 'sneha@gmail.com', 'sneha123', '9876543213', 'Web Developer Trainer', 'STAFF', 'ACTIVE');


-- 4. SCHEDULES TABLE
CREATE TABLE schedules (
    schedule_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_id INT NOT NULL,
    staff_id INT NOT NULL,
    schedule_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    session_type ENUM('THEORY', 'PRACTICAL') NOT NULL,
    topic VARCHAR(255),
    status ENUM('PLANNED', 'COMPLETED', 'CANCELLED') DEFAULT 'PLANNED',
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_schedules_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id),

    CONSTRAINT fk_schedules_module
        FOREIGN KEY (module_id) REFERENCES modules(module_id),

    CONSTRAINT fk_schedules_staff
        FOREIGN KEY (staff_id) REFERENCES users(user_id),

    CONSTRAINT fk_schedules_creator
        FOREIGN KEY (created_by) REFERENCES users(user_id),

    CONSTRAINT chk_schedules_time
        CHECK (end_time > start_time)
);

INSERT INTO schedules
(course_id, module_id, staff_id, schedule_date,
 start_time, end_time, session_type, topic, status, created_by)
VALUES
(1, 1, 2, '2026-12-30', '09:00:00', '11:00:00',
 'THEORY', 'Introduction to Java', 'PLANNED', 1),

(1, 2, 2, '2026-12-31', '11:00:00', '13:00:00',
 'PRACTICAL', 'Classes and Objects', 'PLANNED', 1),

(2, 3, 3, '2027-01-01', '09:00:00', '11:00:00',
 'THEORY', 'Python Introduction', 'PLANNED', 1),

(2, 4, 3, '2027-01-02', '11:00:00', '13:00:00',
 'PRACTICAL', 'Python Functions', 'PLANNED', 1),

(3, 5, 4, '2027-01-03', '10:00:00', '12:00:00',
 'THEORY', 'HTML and CSS Basics', 'PLANNED', 1);


-- 5. TEACHING LOGS TABLE
CREATE TABLE teaching_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    schedule_id INT NOT NULL,
    staff_id INT NOT NULL,
    topics_covered TEXT,
    actual_start_time TIME,
    actual_end_time TIME,
    hours_completed DECIMAL(5,2),
    remarks TEXT,
    status ENUM('PENDING', 'APPROVED', 'REJECTED') DEFAULT 'PENDING',
    reviewed_by INT,
    rejection_reason TEXT,
    reviewed_at TIMESTAMP NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (schedule_id) REFERENCES schedules(schedule_id),
    FOREIGN KEY (staff_id) REFERENCES users(user_id),
    FOREIGN KEY (reviewed_by) REFERENCES users(user_id)
);

INSERT INTO teaching_logs
(schedule_id, staff_id, topics_covered,
 actual_start_time, actual_end_time, hours_completed,
 remarks, status, reviewed_by, reviewed_at)
VALUES
(1, 2, 'Java introduction and basic syntax',
 '09:00:00', '11:00:00', 2.00,
 'Session completed successfully', 'APPROVED', 1, NOW()),

(2, 2, 'Classes and Objects in Java',
 '11:00:00', '13:00:00', 2.00,
 'Practical session completed', 'PENDING', NULL, NULL),

(3, 3, 'Introduction to Python programming',
 '09:00:00', '11:00:00', 2.00,
 'Students understood basic concepts', 'APPROVED', 1, NOW());


-- 6. DISPLAY TABLE RECORDS
SELECT * FROM courses;

SELECT * FROM modules;

SELECT * FROM users;

SELECT * FROM schedules;

SELECT * FROM teaching_logs;
