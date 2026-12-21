# Clinic Appointment & Prescription Database

A normalized SQLite schema for managing outpatient clinic departments, doctors, patients, appointments, and prescriptions. Built as a CS50 SQL final project.

## Schema

Five tables using ISO 8601 `TEXT` timestamps/dates and foreign key constraints (`PRAGMA foreign_keys = ON`):

- `departments` — clinic divisions and floor locations (`UNIQUE(name)`)
- `doctors` — assigned to a department (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`)
- `patients` — registered patients with unique phone numbers
- `appointments` — links patients and doctors, restricts status to `scheduled`, `completed`, or `cancelled` via `CHECK`, and blocks exact double-booking with `UNIQUE(doctor_id, scheduled_at)`
- `prescriptions` — 1:1 with appointments via `UNIQUE(appointment_id)` and `ON DELETE CASCADE`

### Views and indexes

- Views: `upcoming_appointments_view`, `doctor_workload_view`, `patient_history_view`
- Indexes: `idx_doctors_department`, `idx_appointments_patient`, `idx_appointments_schedule_status`

```mermaid
erDiagram
    departments ||--o{ doctors : employs
    patients ||--o{ appointments : books
    doctors ||--o{ appointments : conducts
    appointments ||--o| prescriptions : generates
```

## Usage

```bash
sqlite3 clinic.db < schema.sql
sqlite3 clinic.db < queries.sql
```

## Limitations

- `UNIQUE(doctor_id, scheduled_at)` only prevents booking the exact same timestamp; overlapping slots (for example, 10:00 and 10:15 for a 30-minute visit) would require a duration column and trigger/application check.
- `prescriptions` is modeled as 1:1 per appointment, so multi-medication visits would need a separate line-items table.
