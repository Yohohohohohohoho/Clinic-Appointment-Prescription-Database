# Clinic Appointment & Prescription Database

By **Lekhan Tank**

Video walkthrough: [Watch on YouTube](https://youtu.be/ej_KYwZpxTY?si=XXq0lNJv5iS4OalA)

## Overview

A normalized relational **SQLite** database designed for CS50's Introduction to Databases with SQL (`CS50 SQL`) final project. It models the operational workflow of a multi-department outpatient clinic—from patient registration and conflict-free appointment booking to lifecycle tracking and 1:1 prescription issuance.

## Schema Architecture

Five normalized tables using ISO 8601 `TEXT` dates/timestamps and database-enforced integrity constraints:

- **`departments`**: Clinic divisions and physical floor locations (`UNIQUE(name)`).
- **`doctors`**: Physicians linked to departments (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`).
- **`patients`**: Registered patients with unique phone numbers.
- **`appointments`**: Links patients and doctors, enforces lifecycle states via `CHECK(status IN ('scheduled', 'completed', 'cancelled'))`, and prevents double-booking via `UNIQUE(doctor_id, scheduled_at)`.
- **`prescriptions`**: Linked 1:1 to appointments via `UNIQUE(appointment_id)` with cascading deletes.

### Views & Indexes

- **Views:** `upcoming_appointments_view`, `doctor_workload_view`, `patient_history_view`
- **Indexes:** `idx_doctors_department`, `idx_appointments_patient`, `idx_appointments_schedule_status`

## Entity-Relationship Diagram

```mermaid
erDiagram
    departments ||--o{ doctors : employs
    patients ||--o{ appointments : books
    doctors ||--o{ appointments : conducts
    appointments ||--o| prescriptions : generates
```

## Quick Start

Run the schema and sample queries using SQLite:

```bash
sqlite3 clinic.db < schema.sql
sqlite3 clinic.db < queries.sql
```
