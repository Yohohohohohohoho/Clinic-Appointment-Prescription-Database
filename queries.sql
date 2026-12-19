-- Clinic Appointment & Prescription Database Queries
-- Sample seed data and core operational workflows (CRUD, scheduling, workload, and patient history).

PRAGMA foreign_keys = ON;

-- 1. Seed clinic departments
INSERT INTO "departments" ("name", "floor_location") VALUES
    ('Cardiology', '2nd Floor, East Wing'),
    ('Pediatrics', '1st Floor, West Wing'),
    ('General Medicine', 'Ground Floor, North Wing');

-- 2. Register physicians
INSERT INTO "doctors" ("first_name", "last_name", "email", "department_id") VALUES
    ('Ananya', 'Mehta', 'a.mehta@clinic.example', 1),
    ('Rohan', 'Kulkarni', 'r.kulkarni@clinic.example', 2),
    ('Priya', 'Nair', 'p.nair@clinic.example', 3);

-- 3. Register patients
INSERT INTO "patients" ("first_name", "last_name", "date_of_birth", "phone") VALUES
    ('Aarav', 'Sharma', '1994-05-14', '+91-9820111222'),
    ('Diya', 'Patel', '2016-09-22', '+91-9820333444'),
    ('Kabir', 'Verma', '1988-11-03', '+91-9820555666');

-- 4. Schedule appointments
INSERT INTO "appointments" ("patient_id", "doctor_id", "scheduled_at", "status", "reason") VALUES
    (1, 1, '2026-12-20 10:00:00', 'completed', 'Routine blood pressure follow-up'),
    (2, 2, '2026-12-21 11:30:00', 'scheduled', 'Annual pediatric checkup'),
    (3, 3, '2026-12-21 14:00:00', 'scheduled', 'Persistent fever and cough'),
    (1, 1, '2026-12-22 09:30:00', 'cancelled', 'Rescheduled by patient');

-- 5. Issue prescription for completed visit
INSERT INTO "prescriptions" ("appointment_id", "medication_name", "dosage", "instructions", "issued_date") VALUES
    (1, 'Amlodipine', '5mg', 'Take one tablet daily in the morning', '2026-12-20');

-- 6. Front-desk schedule lookup (upcoming appointments)
SELECT * FROM "upcoming_appointments_view";

-- 7. Doctor workload report across departments
SELECT * FROM "doctor_workload_view";

-- 8. Patient visit and prescription history
SELECT * FROM "patient_history_view"
WHERE "patient_id" = 1;

-- 9. Update appointment status upon completion and issue a prescription
UPDATE "appointments"
SET "status" = 'completed'
WHERE "id" = 3;

INSERT INTO "prescriptions" ("appointment_id", "medication_name", "dosage", "instructions")
VALUES (3, 'Paracetamol', '500mg', 'Take every 6 hours after meals if fever persists');

-- 10. Reschedule an appointment
UPDATE "appointments"
SET "scheduled_at" = '2026-12-23 10:30:00'
WHERE "id" = 2 AND "status" = 'scheduled';

-- 11. Cancel an appointment
UPDATE "appointments"
SET "status" = 'cancelled'
WHERE "id" = 2;
