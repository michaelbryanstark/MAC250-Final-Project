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