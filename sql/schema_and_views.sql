CREATE DATABASE IF NOT EXISTS hospital_star_schema;
USE hospital_star_schema;

-- 1. Dimension Table: Patients (Load patients.csv here)
CREATE TABLE dim_patients (
    patient_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    date_of_birth DATE,
    contact_number VARCHAR(30),
    address VARCHAR(150),
    registration_date DATE,
    insurance_provider VARCHAR(50),
    insurance_number VARCHAR(50),
    email VARCHAR(100)
);

-- 2. Dimension Table: Doctors (Load doctors.csv here)
CREATE TABLE dim_doctors (
    doctor_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(50),
    phone_number VARCHAR(30),
    years_experience INT,
    hospital_branch VARCHAR(100),
    email VARCHAR(100)
);

-- 3. Fact Table 1: Appointments (Load appointments.csv here)
CREATE TABLE fact_appointments (
    appointment_id VARCHAR(20) PRIMARY KEY,
    patient_id VARCHAR(20),
    doctor_id VARCHAR(20),
    appointment_date DATE,
    appointment_time TIME,
    reason_for_visit VARCHAR(50),
    status VARCHAR(30),
    FOREIGN KEY (patient_id) REFERENCES dim_patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES dim_doctors(doctor_id)
);

-- 4. Fact Table 2: Treatments (Load treatments.csv here)
CREATE TABLE fact_treatments (
    treatment_id VARCHAR(20) PRIMARY KEY,
    appointment_id VARCHAR(20),
    treatment_type VARCHAR(50),
    description VARCHAR(100),
    cost DECIMAL(10, 2),
    treatment_date DATE,
    FOREIGN KEY (appointment_id) REFERENCES fact_appointments(appointment_id)
);

-- 5. Fact Table 3: Billing (Load billing.csv here)
CREATE TABLE fact_billing (
    bill_id VARCHAR(20) PRIMARY KEY,
    patient_id VARCHAR(20),
    treatment_id VARCHAR(20),
    bill_date DATE,
    amount DECIMAL(10, 2),
    payment_method VARCHAR(30),
    payment_status VARCHAR(30),
    FOREIGN KEY (patient_id) REFERENCES dim_patients(patient_id),
    FOREIGN KEY (treatment_id) REFERENCES fact_treatments(treatment_id)
);

SELECT 'dim_patients' AS table_name, COUNT(*) AS row_count FROM dim_patients
UNION ALL
SELECT 'dim_doctors', COUNT(*) FROM dim_doctors
UNION ALL
SELECT 'fact_appointments', COUNT(*) FROM fact_appointments
UNION ALL
SELECT 'fact_treatments', COUNT(*) FROM fact_treatments
UNION ALL
SELECT 'fact_billing', COUNT(*) FROM fact_billing;

-- View 1: Enriched Patient Dimension
CREATE OR REPLACE VIEW vw_dim_patients AS
SELECT 
    patient_id,
    CONCAT(first_name, ' ', last_name) AS patient_name,
    gender,
    date_of_birth,
    TIMESTAMPDIFF(YEAR, date_of_birth, '2023-12-31') AS age,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, '2023-12-31') < 30 THEN 'Young Adult (<30)'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, '2023-12-31') BETWEEN 30 AND 50 THEN 'Adult (30-50)'
        WHEN TIMESTAMPDIFF(YEAR, date_of_birth, '2023-12-31') BETWEEN 51 AND 65 THEN 'Middle-Aged (51-65)'
        ELSE 'Senior (65+)'
    END AS age_group,
    registration_date,
    insurance_provider
FROM dim_patients;

-- View 2: Enriched Doctor Dimension
CREATE OR REPLACE VIEW vw_dim_doctors AS
SELECT 
    doctor_id,
    CONCAT('Dr. ', first_name, ' ', last_name) AS doctor_name,
    specialization,
    years_experience,
    CASE 
        WHEN years_experience < 10 THEN 'Junior (<10 yrs)'
        WHEN years_experience BETWEEN 10 AND 20 THEN 'Mid-Career (10-20 yrs)'
        ELSE 'Senior (20+ yrs)'
    END AS experience_tier,
    hospital_branch
FROM dim_doctors;

-- View 3: Master Clinical & Revenue Fact View
CREATE OR REPLACE VIEW vw_fact_clinical_revenue AS
WITH ordered_appointments AS (
    SELECT 
        a.*,
        LAG(a.appointment_date) OVER (
            PARTITION BY a.patient_id 
            ORDER BY a.appointment_date, a.appointment_time
        ) AS prev_visit_date
    FROM fact_appointments a
)
SELECT 
    oa.appointment_id,
    oa.patient_id,
    oa.doctor_id,
    oa.appointment_date,
    DAYNAME(oa.appointment_date) AS day_of_week,
    HOUR(oa.appointment_time) AS appointment_hour,
    oa.reason_for_visit,
    oa.status AS appointment_status,
    CASE WHEN oa.status IN ('No-show', 'Cancelled') THEN 1 ELSE 0 END AS is_missed_appointment,
    CASE 
        WHEN oa.prev_visit_date IS NOT NULL 
             AND DATEDIFF(oa.appointment_date, oa.prev_visit_date) BETWEEN 1 AND 30 
        THEN 1 
        ELSE 0 
    END AS is_30day_return_visit,
    t.treatment_id,
    t.treatment_type,
    t.description AS treatment_protocol,
    b.bill_id,
    b.amount AS billed_amount,
    b.payment_method,
    b.payment_status,
    CASE WHEN b.payment_status = 'Paid' THEN b.amount ELSE 0 END AS collected_revenue,
    CASE WHEN b.payment_status IN ('Pending', 'Failed') THEN b.amount ELSE 0 END AS uncollected_revenue
FROM ordered_appointments oa
LEFT JOIN fact_treatments t 
    ON oa.appointment_id = t.appointment_id
LEFT JOIN fact_billing b 
    ON t.treatment_id = b.treatment_id;

-- Preview your finished Master Fact View
SELECT * FROM vw_fact_clinical_revenue LIMIT 10;






