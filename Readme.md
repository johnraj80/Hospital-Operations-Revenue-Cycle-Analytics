# 🏥 Hospital Operations & Revenue Cycle Analytics (MySQL + Power BI)

An end-to-end healthcare business intelligence project analyzing **200 patient appointments, clinical treatments, and billing records** across 3 hospital branches using a **MySQL 8.0 Star Schema** and an interactive **3-page Power BI executive dashboard**.

---

## 📌 Business Problem & Objectives
Hospital leadership needed data-driven visibility into two critical operational and financial bottlenecks:
1. **Scheduling & Capacity Leakage:** High rates of missed appointments (`No-show` and `Cancelled`) and 30-day patient return visits across medical specializations and peak scheduling windows.
2. **Revenue Cycle Bottlenecks:** Understanding why over two-thirds of billed treatment charges remained uncollected (`Pending` or `Failed`) across payment methods and insurance providers.

---

## 🏗️ Data Architecture (MySQL Star Schema & Semantic Layer)
Five raw relational CSVs (`patients`, `doctors`, `appointments`, `treatments`, `billing`) were normalized in **MySQL 8.0** with enforced Foreign Key constraints and exposed to Power BI via a clean **Semantic View Layer (`vw_*`)** alongside a custom DAX **`Dim_Date`** table:

* **Fact View (`vw_fact_clinical_revenue`):** Joins appointments, treatments, and billing; engineers `is_missed_appointment`, `is_30day_return_visit` (via SQL `LAG()` window function), `collected_revenue`, and `uncollected_revenue`.
* **Dimension Views (`vw_dim_patients`, `vw_dim_doctors`, `Dim_Date`):** Enriches patient age brackets, insurance providers, doctor experience tiers, medical specializations, hospital branches, and chronological calendar attributes.

---

## 📊 Key Findings & Actionable Recommendations

### 1. Executive Overview & Scheduling Operations
* **51.5% Missed Appointment Rate:** Out of **200 total appointments**, only **46 (`23.0%`)** were completed, while **103 (`51.5%`)** resulted in `No-show` or `Cancelled` outcomes.
* **25.0% 30-Day Return Rate:** One in four appointments involved patients returning within 30 days of a prior visit, highlighting opportunities for stronger post-visit care protocols.
* **Peak Bottleneck Windows:** The day-of-week × appointment-hour matrix heatmap reveals concentrated missed-appointment spikes during mid-to-late afternoon slots (`2 PM – 5 PM`), particularly on Tuesdays and Wednesdays.
* **Recommendation:** Deploy automated SMS/WhatsApp reminders 24 hours and 2 hours prior to afternoon appointments and introduce standby overbooking for high no-show time blocks.

### 2. Revenue Cycle & Billing Leakage
* **\$377.82K Revenue at Risk (68.5% Uncollected):** Out of **\$551.25K** in total billed treatments, **\$173.42K (`31.5%`)** was collected (`Paid`), while **\$377.82K** remains tied up in `Pending` or `Failed` payment statuses.
* **Payer & Payment Channel Exposure:** `MedCare Plus` and `WellnessCorp` represent the highest uncollected claim balances, while `Failed` transactions account for ~32%–38% of billed volume across Credit Card, Insurance, and Cash methods.
* **Recommendation:** Audit payment gateway failure codes for Credit Card/Insurance rejections and prioritize daily collections outreach using the **High-Value Unpaid Claims Action List** on Page 3.

---

## 🧮 Featured SQL & DAX Techniques
* **MySQL 8.0:** Relational DDL with `FOREIGN KEY` constraints, Common Table Expressions (CTEs), `LAG()` window functions for patient visit sequencing, `TIMESTAMPDIFF()` age/date calculations, and analytical views.
* **Power BI & DAX:** 1-to-Many Star Schema modeling, dedicated `Dim_Date` table with `Sort by Column`, synced global slicers, conditional heatmap formatting, and time-intelligence measures (`TOTALYTD`, `PREVIOUSMONTH`, `DATEADD`, and `HASONEVALUE` filter-context protection).

---

## 🖼️ Dashboard Previews

### 1. Executive Hospital Overview
![Executive Overview](dashboard_images/Executive_Overview.png)

### 2. Clinical Operations & Scheduling
![Clinical Operations](dashboard_images/Clinical_Operations.png)

### 3. Revenue Cycle & Billing Leakage
![Revenue and Billing](dashboard_images/Revenue_Billing.png)

### 4. Star Schema Data Model
![Star Schema Model](dashboard_images/Data_Modeling.png)

---

## 📁 Repository Structure
```text
hospital-operations-revenue-analytics/
├── data/                           # Raw CSV source files (5 relational tables)
│   ├── patients.csv
│   ├── doctors.csv
│   ├── appointments.csv
│   ├── treatments.csv
│   └── billing.csv
├── sql/
│   ├── 01_schema_and_views.sql     # Star Schema DDL, FK constraints & analytical views
│   └── 02_exploratory_analysis.sql # 6 business deep-dive & KPI validation queries
├── powerbi/
│   └── hospital_analytics.pbix     # Interactive 3-page Power BI report
├── screenshots/                    # Dashboard & Star Schema visual previews
└── README.md
