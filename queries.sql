-- Three device-insight queries. app.py reads this file; .

-- name: Students holding at-risk devices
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

-- name: Usage by device model
-- about: List of all the different devices, how many are checked out, and which ones we might need more of.
SELECT d.deviceName,
       COUNT(*) AS totalCheckouts,
       SUM(CASE WHEN a.holder = 'Student' THEN 1 ELSE 0 END) AS byStudents,
       SUM(CASE WHEN a.holder = 'Teacher' THEN 1 ELSE 0 END) AS byTeachers,
       SUM(CASE WHEN a.returnedDate IS NULL THEN 1 ELSE 0 END) AS stillOut,
       ROUND(AVG(julianday(a.returnedDate) - julianday(a.assignedDate)), 1) AS avgDaysHeldWhenReturned
FROM Devices d
JOIN (SELECT deviceId, assignedDate, returnedDate, 'Student' AS holder
      FROM Student_Device_Assignment
      UNION ALL
      SELECT deviceId, assignedDate, returnedDate, 'Teacher' AS holder
      FROM Teacher_Device_Assignment) a
  ON a.deviceId = d.deviceId
GROUP BY d.deviceName
HAVING COUNT(*) >= 2
ORDER BY totalCheckouts DESC;

-- name: Repair backlog by location
-- about: Devices that currently with IT and are being repaired or are scheduled for repair.
SELECT d.location,
       COUNT(*) AS totalDevices,
       SUM(CASE WHEN d.condition = 'Poor' THEN 1 ELSE 0 END) AS poorDevices,
       SUM(CASE WHEN d.condition = 'Poor'
                 AND d.deviceId NOT IN (SELECT deviceId FROM Student_Device_Assignment WHERE returnedDate IS NULL)
                 AND d.deviceId NOT IN (SELECT deviceId FROM Teacher_Device_Assignment WHERE returnedDate IS NULL)
                THEN 1 ELSE 0 END) AS idleAwaitingRepair,
       ROUND(100.0 * SUM(CASE WHEN d.condition = 'Poor' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pctPoor
FROM Devices d
GROUP BY d.location
HAVING SUM(CASE WHEN d.condition = 'Poor' THEN 1 ELSE 0 END) > 0
ORDER BY idleAwaitingRepair DESC, pctPoor DESC;