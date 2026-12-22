CREATE DATABASE course_mgmt;

USE course_mgmt;

CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(150) NOT NULL,
    description TEXT,
    start_date DATE not null,
    end_date DATE not null,
    total_planned_hours DECIMAL(8,2),
    status ENUM('Active', 'Completed', 'Inactive') not null default 'Active'
);

CREATE TABLE modules (
    module_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_name VARCHAR(150) NOT NULL,
    description TEXT,
    planned_hours DECIMAL(8,2),
    status ENUM('ACTIVE', 'COMPLETED', 'INACTIVE') not null default 'Active',

    FOREIGN KEY (course_id)
    REFERENCES courses(course_id)
);