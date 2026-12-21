-- Seed data and sample workflow queries for the clinic database.

PRAGMA foreign_keys = ON;

INSERT INTO "departments" ("name", "floor_location") VALUES
    ('Cardiology', '2nd Floor, East Wing'),
    ('Pediatrics', '1st Floor, West Wing'),
    ('General Medicine', 'Ground Floor, North Wing');

INSERT INTO "doctors" ("first_name", "last_name", "email", "department_id") VALUES
    ('Ananya', 'Mehta', 'ananya.mehta@clinic.local', 1),
    ('Rohan', 'Kulkarni', 'rohan.kulkarni@clinic.local', 2),
    ('Priya', 'Nair', 'priya.nair@clinic.local', 3);

INSERT INTO "patients" ("first_name", "last_name", "date_of_birth", "phone") VALUES
    ('Aarav', 'Sharma', '1994-05-14', '+91-9820413819'),
    ('Diya', 'Patel', '2016-09-22', '+91-9819274603'),
    ('Kabir', 'Verma', '1988-11-03', '+91-9867502914');

INSERT INTO "appointments" ("patient_id", "doctor_id", "scheduled_at", "status", "reason") VALUES
    (1, 1, '2026-12-20 10:00:00', 'completed', 'Blood pressure follow-up'),
    (2, 2, '2026-12-21 11:30:00', 'scheduled', 'Annual pediatric checkup'),
    (3, 3, '2026-12-21 14:00:00', 'scheduled', 'Fever and cough'),
    (1, 1, '2026-12-22 09:30:00', 'cancelled', 'Rescheduled by patient');

INSERT INTO "prescriptions" ("appointment_id", "medication_name", "dosage", "instructions", "issued_date") VALUES
    (1, 'Amlodipine', '5mg', 'One tablet daily in the morning', '2026-12-20');

-- Reporting queries
SELECT * FROM "upcoming_appointments_view";
SELECT * FROM "doctor_workload_view";
SELECT * FROM "patient_history_view" WHERE "patient_id" = 1;

-- Complete an appointment and issue a prescription
UPDATE "appointments"
SET "status" = 'completed'
WHERE "id" = 3;

INSERT INTO "prescriptions" ("appointment_id", "medication_name", "dosage", "instructions")
VALUES (3, 'Paracetamol', '500mg', 'Every 6 hours after meals if fever persists');

-- Reschedule, then cancel
UPDATE "appointments"
SET "scheduled_at" = '2026-12-23 10:30:00'
WHERE "id" = 2 AND "status" = 'scheduled';

UPDATE "appointments"
SET "status" = 'cancelled'
WHERE "id" = 2;
