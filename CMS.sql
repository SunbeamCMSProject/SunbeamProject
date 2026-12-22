CREATE DATABSE CMS;
USE CMS;

CREATE TABLE users(
    user_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    designation VARCHAR(100),
    role ENUM('Admin', 'Staff') DEFAULT 'Staff',
    status ENUM('Active', 'Inactive')DEFAULT 'Inactive'
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(150) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    total_planned_hours DECIMAL(8,2),
    status ENUM('Active', 'Completed', 'Inactive')
);

CREATE TABLE modules (
    module_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_name VARCHAR(150) NOT NULL,
    description TEXT,
    planned_hours DECIMAL(8,2),
    status ENUM('ACTIVE', 'COMPLETED', 'INACTIVE'),
    FOREIGN KEY (course_id)
    REFERENCES courses(course_id)
);

CREATE TABLE teaching_logs(
    log_id INT PRIMARY KEY,
    schedule_id INT NOT NULL,
    staff_id INT NOT NULL,
    topics_covered TEXT NOT NULL,
    actual_start_time TIME NOT NULL,
    actual_end_time TIME NOT NULL,
    hours_completed DECIMAL(5, 2) NOT NULL,
    remark TEXT,
    status ENUM('Pending', 'Approved', 'Rejected')DEFAULT 'Pending',
    reviewed_by INT,
    rejection_reason TEXT,
    reviewed_at TIMESTAMP,
    submitted_at TIMESTAMP,
    updated_at TIMESTAMP,
    FOREIGN KEY (schedule_id) REFERENCES schedules(schedule_id),
    FOREIGN KEY  (staff_id) REFERENCES schedules(staff_id)
);