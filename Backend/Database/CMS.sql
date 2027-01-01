DROP DATABASE IF EXISTS CMS;
CREATE DATABASE CMS;
USE CMS;

-- 1. Users (handles both Admin and Staff)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    designation VARCHAR(100),
    role ENUM('admin', 'staff') NOT NULL DEFAULT 'staff',
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active'
);

-- inserting in users / staff 
INSERT INTO users (name, email, password, phone, designation, role, status) VALUES
('Rohan Deshmukh', 'admin@cms.edu', 'admin@123', '9822011001', 'Academic Coordinator', 'admin', 'active'),
('Priya Kulkarni', 'priya.k@cms.edu', 'priya@321', '9822011002', 'Senior Faculty - MERN', 'staff', 'active'),
('Amit Joshi', 'amit.j@cms.edu', 'amit@123', '9822011003', 'Assistant Professor - AI/DS', 'staff', 'active'),
('Sneha Patil', 'sneha.p@cms.edu', '@Snehapatil123', '9822011004', 'Lab Instructor - Cloud', 'staff', 'active'),
('Vikram Sawant', 'vikram.s@cms.edu', 'vikrams@456', '9822011005', 'Visiting Faculty - SQL', 'staff', 'inactive');

-- 2. Courses
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(150) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    total_planned_hours DECIMAL(8,2),
    status ENUM('upcoming', 'ongoing', 'completed') NOT NULL DEFAULT 'upcoming',
    CONSTRAINT chk_courses_dates CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_courses_hours CHECK (total_planned_hours IS NULL OR total_planned_hours >= 0)
);

-- inserting in courses
INSERT INTO courses (course_name, description, start_date, end_date, total_planned_hours, status) VALUES
('Full Stack MERN Bootcamp', 'Hands-on training in MongoDB, Express, React, and Node.js.', '2026-10-01', '2026-12-30', 120.00, 'ongoing'),
('Data Science & ML Foundations', 'Python analytics, statistics, SQL, and supervised learning.', '2026-08-15', '2026-11-30', 90.00, 'completed'),
('Cloud & DevOps Essentials', 'Linux, Docker, CI/CD pipelines, and cloud deployment.', '2027-01-04', '2027-03-31', 75.00, 'upcoming');

-- 3. Modules
CREATE TABLE modules (
    module_id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    module_name VARCHAR(150) NOT NULL,
    description TEXT,
    planned_hours DECIMAL(8,2),
    status ENUM('upcoming', 'ongoing', 'completed') NOT NULL DEFAULT 'upcoming',
    CONSTRAINT fk_modules_course FOREIGN KEY (course_id)
        REFERENCES courses(course_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_modules_hours CHECK (planned_hours IS NULL OR planned_hours >= 0)
);

-- inserting in modules
INSERT INTO modules (course_id, module_name, description, planned_hours, status) VALUES
(1, 'Node.js & Express REST APIs', 'Routing, middleware, JWT auth, and MySQL integration.', 40.00, 'ongoing'),
(1, 'React 19 Frontend Architecture', 'Components, hooks, state management, and Bootstrap UI.', 45.00, 'ongoing'),
(2, 'Relational SQL & Query Tuning', 'Joins, indexing, transactions, and reporting queries.', 30.00, 'completed'),
(2, 'Exploratory Data Analysis', 'Pandas, NumPy, visualization, and feature engineering.', 35.00, 'completed'),
(3, 'Containerization with Docker', 'Dockerfiles, volumes, networks, and Compose.', 35.00, 'upcoming'),
(3, 'CI/CD & Cloud Deployment', 'Automated testing, build artifacts, and cloud hosting.', 40.00, 'upcoming');

select * from modules;

-- 4. Weekly Schedules (parent plan for generated daily sessions)
CREATE TABLE weekly_schedules (
    weekly_schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    module_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    working_days JSON NOT NULL,
    created_by INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_weekly_course FOREIGN KEY (course_id)
        REFERENCES courses(course_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_weekly_module FOREIGN KEY (module_id)
        REFERENCES modules(module_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_weekly_creator FOREIGN KEY (created_by)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_weekly_dates CHECK (end_date >= start_date)
);

-- inserting in users / staff 
INSERT INTO weekly_schedules (course_id, module_id, start_date, end_date, working_days, created_by) VALUES
(1, 1, '2027-01-04', '2027-01-09', JSON_ARRAY('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'), 1),
(3, 5, '2027-01-11', '2027-01-15', JSON_ARRAY('monday', 'tuesday', 'wednesday', 'thursday', 'friday'), 1);

-- 5. Daily Schedules (can be standalone or linked to a weekly plan)
CREATE TABLE schedules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    weekly_schedule_id INT NULL,
    course_id INT NOT NULL,
    staff_id INT NOT NULL,
    module_id INT NOT NULL,
    schedule_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    session_type ENUM('theory', 'lab', 'practical') NOT NULL DEFAULT 'theory',
    topic VARCHAR(255),
    status ENUM('scheduled', 'completed', 'missed', 'cancelled') NOT NULL DEFAULT 'scheduled',
    created_by INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_schedules_weekly FOREIGN KEY (weekly_schedule_id)
        REFERENCES weekly_schedules(weekly_schedule_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_course FOREIGN KEY (course_id)
        REFERENCES courses(course_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_module FOREIGN KEY (module_id)
        REFERENCES modules(module_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT fk_schedules_staff FOREIGN KEY (staff_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_creator FOREIGN KEY (created_by)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_schedules_time CHECK (end_time > start_time)
);

-- 4. Daily Schedules (mix of standalone and weekly-linked)
INSERT INTO schedules (weekly_schedule_id, course_id, staff_id, module_id, schedule_date, start_time, end_time, session_type, topic, status, created_by) VALUES
(NULL, 1, 1, 1 ,'2026-12-10', '09:30:00', '11:30:00', 'theory', 'Async/Await and Error Handling in Express', 'completed', 1),
(NULL, 1, 2, 2,'2026-12-14', '14:00:00', '16:30:00', 'lab', 'Building Dynamic Lists and Forms in React', 'scheduled', 1),
(NULL, 2, 3, 3,'2026-11-12', '10:00:00', '12:00:00', 'theory', 'Foreign Keys and Multi-Table Joins', 'completed', 1),
(1,    1, 4, 1,'2027-01-04', '10:00:00', '12:00:00', 'theory', 'Express Middleware & Auth', 'scheduled', 1),
(1,    1, 5, 1,'2027-01-04', '14:00:00', '16:00:00', 'lab', 'REST API CRUD Lab', 'scheduled', 1),
(NULL, 1, 1, 2,'2026-12-22', '15:00:00', '16:30:00', 'theory', 'API Code Review & Mock Viva', 'cancelled', 1);

-- 6. Schedule Staff Assignments (many-to-many between schedules and users/staff)
CREATE TABLE schedule_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    schedule_id INT NOT NULL,
    staff_id INT NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_assignments_schedule FOREIGN KEY (schedule_id)
        REFERENCES schedules(schedule_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_assignments_staff FOREIGN KEY (staff_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_schedule_staff UNIQUE (schedule_id, staff_id)
);

-- 6. Schedule Staff Assignments (includes a shared lab session with 3 staff)
INSERT INTO schedule_assignments (schedule_id, staff_id) VALUES
(1, 2),
(2, 2),
(2, 3),
(2, 4),
(3, 5),
(4, 2),
(5, 2),
(5, 3),
(5, 4),
(6, 2);

-- 7. Weekly Schedule Session Templates (for regeneration & detail views)
CREATE TABLE weekly_schedule_sessions (
    template_id INT AUTO_INCREMENT PRIMARY KEY,
    weekly_schedule_id INT NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    session_type ENUM('theory', 'lab', 'practical') NOT NULL,
    topic VARCHAR(255),
    staff_ids JSON NOT NULL,
    CONSTRAINT fk_template_weekly FOREIGN KEY (weekly_schedule_id)
        REFERENCES weekly_schedules(weekly_schedule_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_template_time CHECK (end_time > start_time)
);

-- 7. Weekly Schedule Session Templates
INSERT INTO weekly_schedule_sessions (weekly_schedule_id, start_time, end_time, session_type, topic, staff_ids) VALUES
(1, '10:00:00', '12:00:00', 'theory', 'Express Middleware & Auth', JSON_ARRAY(2)),
(1, '14:00:00', '16:00:00', 'lab', 'REST API CRUD Lab', JSON_ARRAY(2, 3, 4)),
(2, '09:30:00', '11:30:00', 'theory', 'Docker Architecture', JSON_ARRAY(4)),
(2, '13:00:00', '15:00:00', 'practical', 'Multi-Stage Dockerfile Lab', JSON_ARRAY(3, 4));

select * from weekly_schedule_sessions;
-- 8. Teaching Logs (one log per assigned staff member per schedule)
CREATE TABLE teaching_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    schedule_id INT NOT NULL,
    staff_id INT NOT NULL,
    topics_covered TEXT NOT NULL,
    actual_start_time TIME NOT NULL,
    actual_end_time TIME NOT NULL,
    hours_completed DECIMAL(5,2) NOT NULL,
    remarks TEXT,
    status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    reviewed_by INT NULL,
    rejection_reason TEXT NULL,
    reviewed_at TIMESTAMP NULL DEFAULT NULL,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_logs_schedule FOREIGN KEY (schedule_id)
        REFERENCES schedules(schedule_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_logs_staff FOREIGN KEY (staff_id)
        REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_logs_reviewer FOREIGN KEY (reviewed_by)
        REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT uq_log_schedule_staff UNIQUE (schedule_id, staff_id),
    CONSTRAINT chk_logs_time CHECK (actual_end_time > actual_start_time),
    CONSTRAINT chk_logs_hours CHECK (hours_completed >= 0)
);

INSERT INTO teaching_logs (
    schedule_id, staff_id, topics_covered, actual_start_time, actual_end_time,
    hours_completed, remarks, status, reviewed_by, rejection_reason, reviewed_at
) VALUES
(1, 2, 'Covered try/catch middleware, centralized error handler, and mysql2 pools.', '09:35:00', '11:35:00', 2.00, 'High student participation', 'approved', 1, NULL, '2026-12-10 17:15:00'),
(2, 2, 'Implemented controlled inputs and form validation.', '14:00:00', '16:15:00', 2.25, 'Finished 15 mins early', 'pending', NULL, NULL, NULL),
(2, 3, 'Guided students on state debugging and props.', '14:05:00', '16:30:00', 2.40, 'All labs verified', 'approved', 1, NULL, '2026-12-14 18:00:00'),
(3, 5, 'Walked through INNER/LEFT JOINs and CHECK constraints.', '10:00:00', '11:15:00', 1.25, 'Projector downtime', 'rejected', 1, 'Hours do not match scheduled 2.00h slot; attach session note.', '2026-11-13 10:00:00');

CREATE INDEX idx_modules_course ON modules(course_id);
CREATE INDEX idx_schedules_date_time ON schedules(schedule_date, start_time, end_time);
CREATE INDEX idx_assignments_staff ON schedule_assignments(staff_id);
CREATE INDEX idx_logs_staff_status ON teaching_logs(staff_id, status);

INSERT IGNORE INTO schedule_assignments (schedule_id, staff_id)
SELECT schedule_id, staff_id
FROM schedules
WHERE staff_id IS NOT NULL;

ALTER TABLE schedules
    DROP FOREIGN KEY fk_schedules_staff,
    ADD COLUMN staff_ids JSON NULL AFTER module_id;

UPDATE schedules
SET staff_ids = JSON_ARRAY(staff_id)
WHERE staff_id IS NOT NULL;

ALTER TABLE schedules
    DROP COLUMN staff_id;
   
show tables;
   
select * from users;
   
   
select * from schedules;