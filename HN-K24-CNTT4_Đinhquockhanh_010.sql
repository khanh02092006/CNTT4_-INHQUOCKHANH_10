
DROP DATABASE IF EXISTS project;
CREATE DATABASE project;
USE project;

DROP TABLE IF EXISTS Assignment;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Project;
DROP TABLE IF EXISTS Department;
create table Department (
    dept_id       varchar(5)   not null,
    dept_name     varchar(100) not null,
    location      varchar(100) not null,
    manager_name  varchar(50)  not null,
    CONSTRAINT pk_department PRIMARY KEY (dept_id),
    CONSTRAINT uq_department_name UNIQUE (dept_name)
);

CREATE TABLE Employee (
    emp_id    varchar(5)   not null,
    emp_name  varchar(50)  not null,
    dob       date         not null,
    email     varchar(100) not null,
    phone     varchar(15)  not null,
    dept_id   varchar(5)   not null,
    CONSTRAINT pk_employee PRIMARY KEY (emp_id),
    CONSTRAINT uq_employee_email UNIQUE (email),
    CONSTRAINT uq_employee_phone UNIQUE (phone),
    CONSTRAINT fk_employee_department FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE Project (
    project_id    varchar(5)   not null,
    project_name  varchar(20)  not null,
    start_date    DATE         not null,
    end_date      DATE         not null,
    budget        decimal(10,2) not null,
    CONSTRAINT pk_project PRIMARY KEY (project_id),
    CONSTRAINT uq_project_name UNIQUE (project_name),
    CONSTRAINT chk_project_budget check (budget >= 0),
    CONSTRAINT chk_project_dates check (end_date >= start_date)
);

CREATE TABLE Assignment (
    assignment_id int not null auto_increment,
    emp_id        varchar(5) not null,
    project_id    varchar(5) not null,
    role          varchar(20) not null,
    hours_worked  INT NOT NULL,
    CONSTRAINT pk_assignment PRIMARY KEY (assignment_id),
    CONSTRAINT fk_assignment_employee FOREIGN KEY (emp_id)
        REFERENCES Employee(emp_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_assignment_project FOREIGN KEY (project_id)
        REFERENCES Project(project_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT chk_hours_worked CHECK (hours_worked >= 0)
);

-- PHẦN 1: 
insert into Department (dept_id, dept_name, location, manager_name) VALUES
('D01', 'IT',        'Floor 5', 'Nguyen Van An'),
('D02', 'HR',        'Floor 2', 'Tran Thi Binh'),
('D03', 'Sales',     'Floor 1', 'Le Van Cuong'),
('D04', 'Marketing', 'Floor 3', 'Pham Thi Duong'),
('D05', 'Finance',   'Floor 4', 'Hoang Van Tu');

insert into Employee (emp_id, emp_name, dob, email, phone, dept_id) VALUES
('E001', 'Nguyen Van Tuan', '1990-01-01', 'tuan@mail.com', '0901234567', 'D01'),
('E002', 'Tran Thi Lan',    '1995-05-05', 'lan@mail.com',  '0902345678', 'D02'),
('E003', 'Le Minh Khoi',    '1992-10-10', 'khoi@mail.com', '0903456789', 'D01'),
('E004', 'Pham Hoang Nam',  '1998-12-12', 'nam@mail.com',  '0904567890', 'D03'),
('E005', 'Vu Minh Ha',      '1996-07-07', 'ha@mail.com',   '0905678901', 'D01');

insert into Project (project_id, project_name, start_date, end_date, budget) VALUES
('P001', 'Website Redesign',    '2025-01-01', '2025-06-01',  50000.00),
('P002', 'Mobile App Dev',      '2025-02-01', '2025-08-01',  80000.00),
('P003', 'HR System',           '2025-03-01', '2025-09-01',  30000.00),
('P004', 'Marketing Campaign',  '2025-04-01', '2025-05-01',  10000.00),
('P005', 'AI Research',         '2025-05-01', '2025-12-31', 100000.00);

insert into Assignment (emp_id, project_id, role, hours_worked) VALUES
('E001', 'P001', 'Developer',       150),
('E003', 'P001', 'Tester',          100),
('E001', 'P002', 'Tech Lead',       200),
('E005', 'P005', 'Data Scientist',  180),
('E004', 'P004', 'Content Creator',  50);


-- PHẦN 2: Truy vấn dữ liệu cơ bản

update Department
set location = 'Floor 10'
where dept_id = 'C001';

-- Tăng budget dự án P005 thêm 10% và lùi end_date 1 tháng
update Project
set budget   = budget * 1.10,
    end_date = DATE_ADD(end_date, INTERVAL 1 MONTH)
where project_id = 'P005';

-- Xóa Assignment có hours_worked = 0 hoặc role = "Intern"
delete from Assignment
where hours_worked = 0 or role = 'Intern';

-- Danh sách nhân viên (emp_id, emp_name, email) thuộc phòng ban 'D01'
select emp_id, emp_name, email
from Employee
where dept_id = 'D01';

-- project_name, start_date, budget của dự án có tên chứa 'System'
SELECT project_name, start_date, budget
FROM Project
WHERE project_name LIKE '%System%';

-- Danh sách dự án (project_id, project_name, budget) sắp xếp budget giảm dần
SELECT project_id, project_name, budget
FROM Project
ORDER BY budget DESC;

-- Lấy 3 nhân viên lớn tuổi nhất (dob nhỏ nhất)
SELECT emp_id, emp_name, dob
FROM Employee
ORDER BY dob ASC
LIMIT 3;

-- 10 Lấy (project_id, project_name) bỏ qua 1 bản ghi đầu, lấy 3 bản ghi tiếp theo
SELECT project_id, project_name
FROM Project
ORDER BY project_id
LIMIT 3 OFFSET 1;

-- PHẦN 3: Truy vấn dữ liệu nâng cao
-- 11 assignment_id, emp_name, project_name, role với hours_worked > 100
SELECT
    a.assignment_id,
    e.emp_name,
    p.project_name,
    a.role
FROM Assignment a
JOIN Employee e ON a.emp_id = e.emp_id
JOIN Project  p ON a.project_id = p.project_id
WHERE a.hours_worked > 100;

-- 12 Tất cả phòng ban gồm dept_id, dept_name và emp_name tương ứng (kể cả phòng ban chưa có nhân viên)
SELECT
    d.dept_id,
    d.dept_name,
    e.emp_name
FROM Department d
LEFT JOIN Employee e ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.emp_name;
