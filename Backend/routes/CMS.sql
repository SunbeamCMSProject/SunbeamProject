
CREATE DATABASE CMS;
USE CMS;

-- 1. USERS TABLE

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    designation VARCHAR(100),
    role ENUM('Admin', 'Staff') NOT NULL DEFAULT 'Staff',
    status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Inactive'
);

-- 2. COURSES TABLE

CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(150) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    total_planned_hours DECIMAL(8,2),
    status ENUM('Active', 'Completed', 'Upcoming') NOT NULL DEFAULT 'Active',

    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date),
    CHECK (total_planned_hours IS NULL OR total_planned_hours >= 0)
);

-- 3. MODULES TABLE

CREATE TABLE modules (
    module_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_name VARCHAR(150) NOT NULL,
    description TEXT,
    planned_hours DECIMAL(8,2),
    status ENUM('Ongoing', 'Upcoming', 'Completed') NOT NULL DEFAULT 'Ongoing',

    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    CHECK (planned_hours IS NULL OR planned_hours >= 0)
);

-- 4. WEEKLY SCHEDULES TABLE

CREATE TABLE weekly_schedules (
    weekly_schedule_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    working_days JSON NOT NULL,
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (module_id) REFERENCES modules(module_id),
    FOREIGN KEY (created_by) REFERENCES users(user_id),

    CHECK (end_date >= start_date)
);

-- 5. WEEKLY SCHEDULE TEMPLATES TABLE

CREATE TABLE weekly_schedule_templates (
    template_id INT PRIMARY KEY AUTO_INCREMENT,
    weekly_schedule_id INT NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    session_type ENUM('LECTURE', 'LAB', 'WORKSHOP', 'REVIEW') NOT NULL,
    topic VARCHAR(255),

    FOREIGN KEY (weekly_schedule_id)
    REFERENCES weekly_schedules(weekly_schedule_id)
    ON DELETE CASCADE,

    CHECK (end_time > start_time)
);

-- 6. WEEKLY SCHEDULE STAFF TABLE

CREATE TABLE weekly_schedule_staff (
    id INT PRIMARY KEY AUTO_INCREMENT,
    template_id INT NOT NULL,
    staff_id INT NOT NULL,

    FOREIGN KEY (template_id)
    REFERENCES weekly_schedule_templates(template_id)
    ON DELETE CASCADE,

    FOREIGN KEY (staff_id) REFERENCES users(user_id),

    UNIQUE (template_id, staff_id)
);

-- 7. SCHEDULES TABLE

CREATE TABLE schedules (
    schedule_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_id INT NOT NULL,
    staff_id INT NOT NULL,
    schedule_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    session_type ENUM('LECTURE', 'LAB', 'WORKSHOP', 'REVIEW') NOT NULL DEFAULT 'LECTURE',
    topic VARCHAR(255),
    status ENUM('SCHEDULED', 'COMPLETED', 'CANCELLED', 'RESCHEDULED') NOT NULL DEFAULT 'SCHEDULED',
    created_by INT NOT NULL,
    weekly_schedule_id INT NULL,
    template_id INT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (module_id) REFERENCES modules(module_id),
    FOREIGN KEY (staff_id) REFERENCES users(user_id),
    FOREIGN KEY (created_by) REFERENCES users(user_id),

    FOREIGN KEY (weekly_schedule_id)
    REFERENCES weekly_schedules(weekly_schedule_id)
    ON DELETE CASCADE,

    FOREIGN KEY (template_id)
    REFERENCES weekly_schedule_templates(template_id)
    ON DELETE SET NULL,

    CHECK (end_time > start_time)
);

-- 8. TEACHING LOGS TABLE

CREATE TABLE teaching_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    schedule_id INT NOT NULL,
    staff_id INT NOT NULL,
    topics_covered TEXT NOT NULL,
    actual_start_time TIME NOT NULL,
    actual_end_time TIME NOT NULL,
    hours_completed DECIMAL(5,2) NOT NULL,
    remark TEXT,
    status ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
    reviewed_by INT,
    rejection_reason TEXT,
    reviewed_at TIMESTAMP NULL DEFAULT NULL,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (schedule_id) REFERENCES schedules(schedule_id),
    FOREIGN KEY (staff_id) REFERENCES users(user_id),
    FOREIGN KEY (reviewed_by) REFERENCES users(user_id),

    CHECK (actual_end_time > actual_start_time),
    CHECK (hours_completed >= 0)
);

-- INSERT USERS

INSERT INTO users
(name, email, password, phone, designation, role, status)
VALUES
('Rohan Deshmukh', 'rohan.admin@cms.edu', '$2b$10$hash_admin_01', '9822011001', 'Academic Coordinator', 'Admin', 'Active'),
('Priya Kulkarni', 'priya.k@cms.edu', '$2b$10$hash_staff_02', '9822011002', 'Senior Faculty - MERN', 'Staff', 'Active'),
('Amit Joshi', 'amit.j@cms.edu', '$2b$10$hash_staff_03', '9822011003', 'Assistant Professor - AI/DS', 'Staff', 'Active'),
('Sneha Patil', 'sneha.p@cms.edu', '$2b$10$hash_staff_04', '9822011004', 'Lab Instructor - Cloud', 'Staff', 'Active'),
('Vikram Sawant', 'vikram.s@cms.edu', '$2b$10$hash_staff_05', '9822011005', 'Visiting Faculty - SQL', 'Staff', 'Inactive');

-- INSERT COURSES

INSERT INTO courses
(course_name, description, start_date, end_date, total_planned_hours, status)
VALUES
('Full Stack MERN Bootcamp', 'Hands-on training in MongoDB, Express, React, and Node.js.', '2026-10-01', '2026-12-30', 120.00, 'Active'),
('Data Science & ML Foundations', 'Python analytics, statistics, SQL, and supervised learning.', '2026-08-15', '2026-11-30', 90.00, 'Completed'),
('Cloud & DevOps Essentials', 'Linux, Docker, CI/CD pipelines, and cloud deployment.', '2026-11-01', '2027-02-15', 75.00, 'Active');

-- INSERT MODULES

INSERT INTO modules
(course_id, module_name, description, planned_hours, status)
VALUES
(1, 'Node.js & Express REST APIs', 'Routing, middleware, JWT auth, and MySQL/Mongo integration.', 40.00, 'Ongoing'),
(1, 'React 19 Frontend Architecture', 'Components, hooks, state management, and Bootstrap UI.', 45.00, 'Ongoing'),
(2, 'Relational SQL & Query Tuning', 'Joins, indexing, transactions, and reporting queries.', 30.00, 'Completed'),
(2, 'Exploratory Data Analysis', 'Pandas, NumPy, visualization, and feature engineering.', 35.00, 'Completed'),
(3, 'Containerization with Docker', 'Dockerfiles, volumes, networks, and Compose.', 35.00, 'Upcoming'),
(3, 'GitHub Actions & Deployment', 'Automated testing, build artifacts, and cloud hosting.', 40.00, 'Ongoing');

-- INSERT SCHEDULES

INSERT INTO schedules (
    course_id, module_id, staff_id, schedule_date, start_time, end_time,
    session_type, topic, status, created_by
)
VALUES
(1, 1, 2, '2026-12-10', '09:30:00', '11:30:00', 'LECTURE', 'Async/Await and Error Handling in Express', 'COMPLETED', 1),
(1, 2, 2, '2026-12-14', '14:00:00', '16:30:00', 'LAB', 'Building Dynamic Lists and Forms in React', 'COMPLETED', 1),
(2, 3, 5, '2026-11-12', '10:00:00', '12:00:00', 'LECTURE', 'Foreign Keys and Multi-Table Joins', 'COMPLETED', 1),
(2, 4, 3, '2026-11-18', '11:00:00', '13:00:00', 'WORKSHOP', 'Data Cleaning with Pandas', 'COMPLETED', 1),
(3, 5, 4, '2026-12-26', '09:00:00', '11:00:00', 'LAB', 'Multi-Stage Builds and Volume Mounting', 'SCHEDULED', 1),
(1, 1, 2, '2026-12-22', '15:00:00', '16:30:00', 'REVIEW', 'API Code Review & Mock Viva', 'CANCELLED', 1);

-- INSERT TEACHING LOGS

INSERT INTO teaching_logs (
    schedule_id, staff_id, topics_covered, actual_start_time, actual_end_time,
    hours_completed, remark, status, reviewed_by, rejection_reason, reviewed_at
)
VALUES
(1, 2, 'Covered try/catch middleware, centralized error handler, and mysql2 pools.', '09:35:00', '11:35:00', 2.00, 'High student participation', 'Approved', 1, NULL, '2026-12-10 17:15:00'),
(2, 2, 'Implemented controlled inputs, edit mode, and delete actions.', '14:00:00', '16:15:00', 2.25, 'Finished 15 mins early after Q&A', 'Pending', NULL, NULL, NULL),
(3, 5, 'Walked through INNER/LEFT JOINs and CHECK constraints.', '10:00:00', '11:15:00', 1.25, 'Lab projector downtime for 30 mins', 'Rejected', 1, 'Hours do not match scheduled 2.00h slot; attach session note.', '2026-11-13 10:00:00'),
(4, 3, 'Handled missing values, duplicates, and groupby aggregations.', '11:00:00', '13:05:00', 2.00, 'All learners completed notebook', 'Approved', 1, NULL, '2026-11-19 09:30:00');

-- DISPLAY ALL TABLES

SELECT * FROM users;
SELECT * FROM courses;
SELECT * FROM modules;
SELECT * FROM weekly_schedules;
SELECT * FROM weekly_schedule_templates;
SELECT * FROM weekly_schedule_staff;
SELECT * FROM schedules;
SELECT * FROM teaching_logs;
