--tables

DROP TABLE IF EXISTS Teacher_Device_Assignment;

DROP TABLE IF EXISTS Student_Device_Assignment;

DROP TABLE IF EXISTS Teachers;

DROP TABLE IF EXISTS Students;

DROP TABLE IF EXISTS Devices;

CREATE TABLE Teachers (
    teacherId INT NOT NULL PRIMARY KEY,
    firstName VARCHAR(50) NOT NULL,
    lastName VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    createdAt DATE DEFAULT CURRENT_DATE
);

CREATE TABLE Students (
    studentId INT NOT NULL PRIMARY KEY,
    firstName VARCHAR(50) NOT NULL,
    lastName VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    createdAt DATE DEFAULT CURRENT_DATE
);

CREATE TABLE Devices (
    deviceId INT NOT NULL PRIMARY KEY,
    deviceName VARCHAR(50) NOT NULL,
    assetTag VARCHAR(50) NOT NULL,
    serialNum VARCHAR(50) NOT NULL,
    location VARCHAR(50) NOT NULL,
    condition VARCHAR(50) NOT NULL,
    battery VARCHAR(50) NOT NULL,
    damage VARCHAR(50) NOT NULL,
    notes VARCHAR(200) NOT NULL,
    assignedDate DATE,
    returnedDate DATE
);

CREATE TABLE Teacher_Device_Assignment (
    assignmentId INT NOT NULL PRIMARY KEY,
    deviceId INT NOT NULL,
    teacherId INT NOT NULL,
    assignedDate DATE NOT NULL,
    returnedDate DATE,
    FOREIGN KEY (deviceId) REFERENCES Devices (deviceId),
    FOREIGN KEY (teacherId) REFERENCES Teachers (teacherId)
);

CREATE TABLE Student_Device_Assignment (
    assignmentId INT NOT NULL PRIMARY KEY,
    deviceId INT NOT NULL,
    studentId INT NOT NULL,
    assignedDate DATE NOT NULL,
    returnedDate DATE,
    FOREIGN KEY (deviceId) REFERENCES Devices (deviceId),
    FOREIGN KEY (studentId) REFERENCES Students (studentId)
);

--seed data
INSERT INTO Teachers (teacherId, firstName, lastName, email, createdAt) VALUES
    (1,  'Oliver',  'Owens',    'oliver.owens@school.edu',    '2026-08-10'),
    (2,  'Priya',   'Rivera',   'priya.rivera@school.edu',    '2026-08-10'),
    (3,  'Elijah',  'Campbell', 'elijah.campbell@school.edu', '2026-08-10'),
    (4,  'Omar',    'Price',    'omar.price@school.edu',      '2026-08-10'),
    (5,  'Imani',   'Fisher',   'imani.fisher@school.edu',    '2026-08-10'),
    (6,  'Nia',     'Webb',     'nia.webb@school.edu',        '2026-08-10'),
    (7,  'Jasmine', 'Howard',   'jasmine.howard@school.edu',  '2026-08-10'),
    (8,  'Brooklyn','Edwards',  'brooklyn.edwards@school.edu','2026-08-10'),
    (9,  'Emma',    'Moreno',   'emma.moreno@school.edu',     '2026-08-10'),
    (10, 'Mia',     'Ortiz',    'mia.ortiz@school.edu',       '2026-08-10');

INSERT INTO Students (studentId, firstName, lastName, email, createdAt) VALUES
    (1,  'Jasmine', 'Coleman',  'jasmine.coleman@student.school.edu', '2026-08-21'),
    (2,  'Fatima',  'Harris',   'fatima.harris@student.school.edu',   '2026-08-27'),
    (3,  'Leo',     'Cooper',   'leo.cooper@student.school.edu',      '2026-08-26'),
    (4,  'Marcus',  'Rivera',   'marcus.rivera@student.school.edu',   '2026-08-23'),
    (5,  'Amir',    'Davis',    'amir.davis@student.school.edu',      '2026-08-28'),
    (6,  'Nia',     'Campbell', 'nia.campbell@student.school.edu',    '2026-08-22'),
    (7,  'Evelyn',  'Garcia',   'evelyn.garcia@student.school.edu',   '2026-08-21'),
    (8,  'Amir',    'Nguyen',   'amir.nguyen@student.school.edu',     '2026-08-17'),
    (9,  'Savannah','Murphy',   'savannah.murphy@student.school.edu', '2026-08-24'),
    (10, 'Abigail', 'Nakamura', 'abigail.nakamura@student.school.edu','2026-08-27');

-- assignedDate / returnedDate on Devices mirror each device's most recent assignment.
INSERT INTO Devices (deviceId, deviceName, assetTag, serialNum, location, condition, battery, damage, notes, assignedDate, returnedDate) VALUES
    (1,  'Chromebook 14', 'CB-001', 'SN-CB-1001', 'Room 101', 'Excellent', '95%', 'None',           'Like new',           '2026-09-01', NULL),
    (2,  'Chromebook 14', 'CB-002', 'SN-CB-1002', 'Room 101', 'Good',      '88%', 'None',           'Charger included',   '2026-09-01', NULL),
    (3,  'Chromebook 14', 'CB-003', 'SN-CB-1003', 'Room 102', 'Fair',      '58%', 'Scuffed screen', 'Heavy use',          '2026-09-02', NULL),
    (4,  'Chromebook 14', 'CB-004', 'SN-CB-1004', 'Room 102', 'Poor',      '34%', 'Cracked screen', 'Waiting on repair',  '2026-09-02', NULL),
    (5,  'Chromebook 14', 'CB-005', 'SN-CB-1005', 'Library',  'Good',      '81%', 'None',           'None',               '2026-09-03', NULL),
    (6,  'Chromebook 14', 'CB-006', 'SN-CB-1006', 'Library',  'Poor',      '29%', 'Missing keys',   'Needs repair',       '2026-09-02', '2026-10-10'),
    (7,  'Chromebook 14', 'CB-007', 'SN-CB-1007', 'Cart A',   'Fair',      '72%', 'Worn keys',      'Cart rotation',      '2026-10-20', NULL),
    (8,  'Chromebook 14', 'CB-008', 'SN-CB-1008', 'Storage',  'Poor',      '41%', 'Cracked screen', 'Out of service',     '2026-09-05', '2026-11-02'),
    (9,  'iPad 9th Gen',  'IP-001', 'SN-IP-2001', 'Cart A',   'Excellent', '97%', 'None',           'New this year',      '2026-09-04', NULL),
    (10, 'iPad 9th Gen',  'IP-002', 'SN-IP-2002', 'Cart A',   'Good',      '85%', 'None',           'Case included',      '2026-09-04', NULL),
    (11, 'iPad 9th Gen',  'IP-003', 'SN-IP-2003', 'Room 101', 'Fair',      '55%', 'Scratched lid',  'Battery draining',   '2026-09-05', NULL),
    (12, 'iPad 9th Gen',  'IP-004', 'SN-IP-2004', 'Storage',  'Poor',      '33%', 'Broken hinge',   'Needs repair',       '2026-09-06', '2026-10-30'),
    (13, 'iPad 9th Gen',  'IP-005', 'SN-IP-2005', 'Library',  'Good',      '90%', 'None',           'None',               '2026-09-25', '2026-11-20'),
    (14, 'iPad 9th Gen',  'IP-006', 'SN-IP-2006', 'Cart A',   'Good',      '79%', 'None',           'None',               NULL, NULL),
    (15, 'Dell Latitude 5420', 'DL-001', 'SN-DL-3001', 'Room 102', 'Good', '92%', 'None',          'Teacher laptop',     '2026-08-25', NULL),
    (16, 'Dell Latitude 5420', 'DL-002', 'SN-DL-3002', 'Room 101', 'Fair', '61%', 'Dented corner', 'Heavy use',          '2026-08-25', NULL),
    (17, 'Dell Latitude 5420', 'DL-003', 'SN-DL-3003', 'Library',  'Good', '87%', 'None',          'Case included',      '2026-08-26', NULL),
    (18, 'Dell Latitude 5420', 'DL-004', 'SN-DL-3004', 'Storage',  'Poor', '47%', 'Bent frame',    'Waiting on repair',  '2026-08-25', '2026-11-12'),
    (19, 'Surface Go 3',  'SG-001', 'SN-SG-4001', 'Room 102', 'Excellent', '99%', 'None',          'New this year',      '2026-08-26', NULL),
    (20, 'Surface Go 3',  'SG-002', 'SN-SG-4002', 'Cart A',   'Fair',      '56%', 'Worn keys',     'Charger replaced',   '2026-08-27', NULL);

INSERT INTO Teacher_Device_Assignment (assignmentId, deviceId, teacherId, assignedDate, returnedDate) VALUES
    (1, 15, 1, '2026-08-25', NULL),
    (2, 16, 2, '2026-08-25', NULL),
    (3, 17, 3, '2026-08-26', NULL),
    (4, 19, 4, '2026-08-26', NULL),
    (5, 20, 5, '2026-08-27', NULL),
    (6, 18, 6, '2026-08-25', '2026-11-12'),
    (7, 16, 7, '2026-08-20', '2026-08-24');

INSERT INTO Student_Device_Assignment (assignmentId, deviceId, studentId, assignedDate, returnedDate) VALUES
    (1,  1,  1,  '2026-09-01', NULL),
    (2,  2,  2,  '2026-09-01', NULL),
    (3,  3,  3,  '2026-09-02', NULL),
    (4,  4,  4,  '2026-09-02', NULL),
    (5,  5,  5,  '2026-09-03', NULL),
    (6,  7,  6,  '2026-09-01', '2026-10-15'),
    (7,  7,  7,  '2026-10-20', NULL),
    (8,  9,  8,  '2026-09-04', NULL),
    (9,  10, 9,  '2026-09-04', NULL),
    (10, 11, 10, '2026-09-05', NULL),
    (11, 13, 1,  '2026-08-28', '2026-09-20'),
    (12, 13, 3,  '2026-09-25', '2026-11-20'),
    (13, 6,  2,  '2026-09-02', '2026-10-10'),
    (14, 8,  5,  '2026-09-05', '2026-11-02'),
    (15, 12, 6,  '2026-09-06', '2026-10-30');

    --queries
    -- name: Students with devices that require service
-- about: List of devices that are in need of immediate repair or will soon.
SELECT s.firstName || ' ' || s.lastName AS student,
       s.email,
       d.assetTag,
       d.deviceName,
       d.condition,
       d.damage,
       d.battery,
       sda.assignedDate
FROM Student_Device_Assignment sda
JOIN Students s ON s.studentId = sda.studentId
JOIN Devices  d ON d.deviceId  = sda.deviceId
WHERE sda.returnedDate IS NULL
  AND (d.condition = 'Poor'
       OR CAST(REPLACE(d.battery, '%', '') AS INTEGER) < 60)
ORDER BY CAST(REPLACE(d.battery, '%', '') AS INTEGER) ASC;

-- name: Device Usage
-- about: List of all the different devices, how many are checked out, and which ones we might need more of.
SELECT d.deviceName,
       COUNT(*) AS totalDevices,
       SUM(CASE WHEN a.returnedDate IS NULL THEN 1 ELSE 0 END) AS stillOut
FROM Devices d
JOIN (SELECT deviceId, assignedDate, returnedDate, 'Student' AS holder
      FROM Student_Device_Assignment
      UNION ALL
      SELECT deviceId, assignedDate, returnedDate, 'Teacher' AS holder
      FROM Teacher_Device_Assignment) a
  ON a.deviceId = d.deviceId
GROUP BY d.deviceName
HAVING COUNT(*) >= 2
ORDER BY totalDevices DESC;

-- name: Repairs to be completed
-- about: Devices that currently with IT and are being repaired or are scheduled for repair.
SELECT d.location,
       COUNT(*) AS totalDevices,
       SUM(CASE WHEN d.condition = 'Poor' THEN 1 ELSE 0 END) AS poorDevices,
       SUM(CASE WHEN d.condition = 'Poor'
                 AND d.deviceId NOT IN (SELECT deviceId FROM Student_Device_Assignment WHERE returnedDate IS NULL)
                 AND d.deviceId NOT IN (SELECT deviceId FROM Teacher_Device_Assignment WHERE returnedDate IS NULL)
                THEN 1 ELSE 0 END) AS AwaitingRepair 
                --this totals up the devices that need repair and are not assigned to anyone
FROM Devices d
GROUP BY d.location
HAVING SUM(CASE WHEN d.condition = 'Poor' THEN 1 ELSE 0 END) > 0
ORDER BY AwaitingRepair DESC;