CREATE DATABASE course_mgmt;

USE course_mgmt;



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