-- Clinic Appointment & Prescription Database Schema
-- SQLite relational schema for outpatient clinic scheduling, conflict prevention, and prescriptions.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS "departments" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "floor_location" TEXT NOT NULL,
    PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "doctors" (
    "id" INTEGER,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT NOT NULL,
    "email" TEXT NOT NULL UNIQUE,
    "department_id" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("department_id") REFERENCES "departments"("id")
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS "patients" (
    "id" INTEGER,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT NOT NULL,
    "date_of_birth" TEXT NOT NULL,
    "phone" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "appointments" (
    "id" INTEGER,
    "patient_id" INTEGER NOT NULL,
    "doctor_id" INTEGER NOT NULL,
    "scheduled_at" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'scheduled' CHECK("status" IN ('scheduled', 'completed', 'cancelled')),
    "reason" TEXT,
    PRIMARY KEY("id"),
    UNIQUE("doctor_id", "scheduled_at"),
    FOREIGN KEY("patient_id") REFERENCES "patients"("id")
        ON DELETE CASCADE,
    FOREIGN KEY("doctor_id") REFERENCES "doctors"("id")
        ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS "prescriptions" (
    "id" INTEGER,
    "appointment_id" INTEGER NOT NULL UNIQUE,
    "medication_name" TEXT NOT NULL,
    "dosage" TEXT NOT NULL,
    "instructions" TEXT,
    "issued_date" TEXT NOT NULL DEFAULT (DATE('now')),
    PRIMARY KEY("id"),
    FOREIGN KEY("appointment_id") REFERENCES "appointments"("id")
        ON DELETE CASCADE
);

-- Indexes for common lookup and reporting queries
CREATE INDEX IF NOT EXISTS "idx_doctors_department"
    ON "doctors"("department_id");

CREATE INDEX IF NOT EXISTS "idx_appointments_patient"
    ON "appointments"("patient_id");

CREATE INDEX IF NOT EXISTS "idx_appointments_schedule_status"
    ON "appointments"("scheduled_at", "status");

-- Reporting Views
CREATE VIEW IF NOT EXISTS "upcoming_appointments_view" AS
SELECT
    "a"."id" AS "appointment_id",
    "a"."scheduled_at",
    "p"."first_name" || ' ' || "p"."last_name" AS "patient_name",
    "p"."phone" AS "patient_phone",
    "d"."first_name" || ' ' || "d"."last_name" AS "doctor_name",
    "dept"."name" AS "department_name",
    "dept"."floor_location",
    "a"."reason"
FROM "appointments" AS "a"
JOIN "patients" AS "p" ON "a"."patient_id" = "p"."id"
JOIN "doctors" AS "d" ON "a"."doctor_id" = "d"."id"
JOIN "departments" AS "dept" ON "d"."department_id" = "dept"."id"
WHERE "a"."status" = 'scheduled'
ORDER BY "a"."scheduled_at" ASC;

CREATE VIEW IF NOT EXISTS "doctor_workload_view" AS
SELECT
    "d"."id" AS "doctor_id",
    "d"."first_name" || ' ' || "d"."last_name" AS "doctor_name",
    "dept"."name" AS "department_name",
    COUNT("a"."id") AS "total_appointments",
    SUM(CASE WHEN "a"."status" = 'scheduled' THEN 1 ELSE 0 END) AS "scheduled_count",
    SUM(CASE WHEN "a"."status" = 'completed' THEN 1 ELSE 0 END) AS "completed_count",
    SUM(CASE WHEN "a"."status" = 'cancelled' THEN 1 ELSE 0 END) AS "cancelled_count"
FROM "doctors" AS "d"
JOIN "departments" AS "dept" ON "d"."department_id" = "dept"."id"
LEFT JOIN "appointments" AS "a" ON "d"."id" = "a"."doctor_id"
GROUP BY "d"."id", "d"."first_name", "d"."last_name", "dept"."name";

CREATE VIEW IF NOT EXISTS "patient_history_view" AS
SELECT
    "p"."id" AS "patient_id",
    "p"."first_name" || ' ' || "p"."last_name" AS "patient_name",
    "a"."id" AS "appointment_id",
    "a"."scheduled_at",
    "a"."status",
    "d"."first_name" || ' ' || "d"."last_name" AS "doctor_name",
    "dept"."name" AS "department_name",
    "rx"."medication_name",
    "rx"."dosage",
    "rx"."instructions",
    "rx"."issued_date"
FROM "patients" AS "p"
JOIN "appointments" AS "a" ON "p"."id" = "a"."patient_id"
JOIN "doctors" AS "d" ON "a"."doctor_id" = "d"."id"
JOIN "departments" AS "dept" ON "d"."department_id" = "dept"."id"
LEFT JOIN "prescriptions" AS "rx" ON "a"."id" = "rx"."appointment_id"
ORDER BY "a"."scheduled_at" DESC;
