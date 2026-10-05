-- ==============================================================================
-- MoTA Central Scholarship Platform - Supabase Unified Schema & Updates
-- Run this in your Supabase SQL Editor: https://supabase.com/dashboard/project/kvkptkctpiubbtoixxpm/sql
-- ==============================================================================

-- 1. MODIFY EXISTING TABLES (Safe to run if columns already exist)
-- ------------------------------------------------------------------------------
ALTER TABLE students
  ADD COLUMN IF NOT EXISTS dob DATE,
  ADD COLUMN IF NOT EXISTS gender VARCHAR(20) DEFAULT 'Male',
  ADD COLUMN IF NOT EXISTS email VARCHAR(150),
  ADD COLUMN IF NOT EXISTS district VARCHAR(100),
  ADD COLUMN IF NOT EXISTS address TEXT,
  ADD COLUMN IF NOT EXISTS pincode VARCHAR(10),
  ADD COLUMN IF NOT EXISTS annual_income NUMERIC(10, 2);

ALTER TABLE applications
  ADD COLUMN IF NOT EXISTS academic_year VARCHAR(20) DEFAULT '2024-25',
  ADD COLUMN IF NOT EXISTS course_name VARCHAR(150),
  ADD COLUMN IF NOT EXISTS year_of_study VARCHAR(50),
  ADD COLUMN IF NOT EXISTS previous_qualification VARCHAR(100),
  ADD COLUMN IF NOT EXISTS previous_percentage NUMERIC(5, 2),
  ADD COLUMN IF NOT EXISTS day_scholar_or_hosteller VARCHAR(30) DEFAULT 'Day Scholar',
  ADD COLUMN IF NOT EXISTS bank_name VARCHAR(100),
  ADD COLUMN IF NOT EXISTS account_number_masked VARCHAR(50),
  ADD COLUMN IF NOT EXISTS ifsc_code VARCHAR(20);

ALTER TABLE schemes
  ADD COLUMN IF NOT EXISTS description TEXT,
  ADD COLUMN IF NOT EXISTS target_education_level VARCHAR(100),
  ADD COLUMN IF NOT EXISTS eligible_gender VARCHAR(20) DEFAULT 'ALL';

-- 2. CREATE NEW TABLES
-- ------------------------------------------------------------------------------

-- Student Notifications (For deficiency alerts, sanction approvals, DBT release)
CREATE TABLE IF NOT EXISTS student_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    application_id VARCHAR(50) REFERENCES applications(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'info', -- 'alert', 'info', 'success', 'warning'
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_notifications_student ON student_notifications(student_id);

-- JAGO AI Assistant Chat History & Analytics
CREATE TABLE IF NOT EXISTS jago_chat_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    language_code VARCHAR(10) DEFAULT 'EN', -- 'EN', 'HI', 'MR', 'TE', 'TA'
    query_text TEXT NOT NULL,
    response_text TEXT NOT NULL,
    intent_detected VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_jago_student ON jago_chat_history(student_id);

-- 3. ENABLE REALTIME REPLICATION (Instant Web Dashboard <-> Mobile App Sync)
-- ------------------------------------------------------------------------------
ALTER PUBLICATION supabase_realtime ADD TABLE 
  applications, 
  deficiencies, 
  disbursements, 
  student_documents,
  student_notifications;

-- 4. SEED / REFRESH INITIAL DEMO DATA
-- ------------------------------------------------------------------------------

-- Schemes
INSERT INTO schemes (code, name, max_income_limit, estimated_benefit_min, estimated_benefit_max, legacy_source, target_education_level, description) VALUES
('PRE_MATRIC', 'Pre-Matric Scholarship for ST Students', 250000, 3500, 7000, 'NSP', 'Class 9-10', 'Financial support for tribal students in secondary school to minimize dropout rates.'),
('PMS_ST', 'Post-Matric Scholarship for ST Students', 250000, 15000, 25000, 'NSP', 'Class 11 to PG', 'Comprehensive tuition and maintenance allowance for post-secondary and higher education.'),
('TOP_CLASS', 'Top Class Education Scheme for ST Students', 600000, 25000, 100000, 'NSP', 'Premier Institutes (IIT/NIT/IIM)', 'Full tuition support and living stipends for notified premier institutions.'),
('NFST', 'National Fellowship for Higher Education of ST Students', NULL, 31000, 35000, 'SFMP_CANARA', 'M.Phil & Ph.D.', 'Direct fellowships for tribal scholars pursuing advanced research degrees.'),
('NOS', 'National Overseas Scholarship for ST Students', 800000, 500000, 2500000, 'NOS_STANDALONE', 'Masters & Ph.D. Abroad', 'International scholarship covering overseas tuition, travel, and living stipends.')
ON CONFLICT (code) DO UPDATE SET
  description = EXCLUDED.description,
  target_education_level = EXCLUDED.target_education_level;

-- Institutes
INSERT INTO institutes (id, name, aishe_code, is_top_class_eligible, district, state, nodal_officer_name, nodal_officer_phone) VALUES
('11111111-1111-1111-1111-111111111111', 'NIT Jamshedpur', 'U-0205', TRUE, 'Ranchi', 'Jharkhand', 'Dr. P. K. Soren', '+91 94311-54321'),
('22222222-2222-2222-2222-222222222222', 'IIT Indore', 'U-0012', TRUE, 'Mandla', 'Madhya Pradesh', 'Prof. Rajesh Sharma', '+91 98260-12345'),
('33333333-3333-3333-3333-333333333333', 'Utkal University', 'U-0355', FALSE, 'Sundargarh', 'Odisha', 'Dr. B. K. Patra', '+91 94370-98765')
ON CONFLICT (id) DO NOTHING;

-- Students (Matching both mobile app and dashboard mock profiles)
INSERT INTO students (id, apaar_id, full_name, aadhaar_masked, tribe_community, is_pvtg, domicile_state, district, address, current_class_or_degree, current_institute_id, phone, dob, gender, annual_income) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'AP-8849-2024', 'Ananya Birsa Munda', '•••• •••• 8849', 'Munda Tribe', FALSE, 'Jharkhand', 'Ranchi', 'Village Hesag, Hatia, Ranchi', 'B.Tech Civil (Sem 3)', '11111111-1111-1111-1111-111111111111', '+91 98765-43210', '2004-06-15', 'Female', 180000),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'AP-3482-2024', 'Sunil Mankur Gond', '•••• •••• 3482', 'Gond Tribe', FALSE, 'Madhya Pradesh', 'Mandla', 'Ward 4, Bichhiya, Mandla', 'B.Tech CSE (Year 1)', '22222222-2222-2222-2222-222222222222', '+91 87654-32109', '2005-08-20', 'Male', 220000),
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'AP-5189-2024', 'Meena Oraon', '•••• •••• 5189', 'Oraon Tribe', FALSE, 'Odisha', 'Sundargarh', 'Rajgangpur Road, Sundargarh', 'Ph.D Anthropology', '33333333-3333-3333-3333-333333333333', '+91 76543-21098', '2000-03-11', 'Female', 140000)
ON CONFLICT (id) DO NOTHING;

-- Applications
INSERT INTO applications (id, student_id, scheme_code, institute_id, status, current_stage, health_score, sanctioned_amount, sanction_order_no, flagged_exception, legacy_source, academic_year, course_name, year_of_study, bank_name, account_number_masked, ifsc_code) VALUES
('MOTA-2024-88492', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'PMS_ST', '11111111-1111-1111-1111-111111111111', 'Under Verification', 3, 90, 15000, 'MoTA/PMS/2024/771', 'DigiLocker Verified', 'NSP', 'AY 2024–25', 'B.Tech Civil Engineering', '2nd Year (Semester 3)', 'Bank of India', '•••• •••• 8841', 'BKID0004910'),
('MOTA-2024-34821', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'TOP_CLASS', '22222222-2222-2222-2222-222222222222', 'Under Verification', 2, 70, 25000, 'MoTA/TC/2024/104', 'Income Discrepancy', 'NSP', 'AY 2024–25', 'B.Tech Computer Science', '1st Year (Semester 1)', 'Punjab National Bank', '•••• •••• 3482', 'PUNB0123400'),
('MOTA-2024-51892', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'NFST', '33333333-3333-3333-3333-333333333333', 'Sanctioned', 4, 100, 20000, 'MoTA/NFST/2024/044', 'Officer Cleared', 'SFMP_CANARA', 'AY 2024–25', 'Ph.D Anthropology', 'Year 2', 'State Bank of India', '•••• •••• 4412', 'SBIN0000438')
ON CONFLICT (id) DO NOTHING;

-- Initial Deficiencies
INSERT INTO deficiencies (application_id, document_type, rejection_reason, action_required_en, action_required_hi, due_date, status) VALUES
('MOTA-2024-88492', 'Income Certificate', 'Certificate expired on 31-03-2024. Current financial year required.', 'Please upload fresh Income Certificate valid for FY 2024–25 via DigiVault or Tehsil portal.', 'कृपया डिजीवॉल्ट या तहसील पोर्टल के माध्यम से वित्तीय वर्ष 2024-25 के लिए वैध नया आय प्रमाण पत्र अपलोड करें।', CURRENT_DATE + INTERVAL '7 days', 'Pending')
ON CONFLICT DO NOTHING;

-- Initial Notifications
INSERT INTO student_notifications (student_id, application_id, title, message, type) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'MOTA-2024-88492', 'Action Required: Income Certificate', 'DTWO has requested an updated income certificate for FY 2024-25.', 'alert'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'MOTA-2024-88492', 'Aadhaar Seeded & Active', 'Your Bank of India account is successfully seeded with NPCI for DBT release.', 'success')
ON CONFLICT DO NOTHING;

-- Initial Disbursements
INSERT INTO disbursements (application_id, amount, status, utr_number, bank_name, account_masked) VALUES
('MOTA-2024-51892', 20000, 'Success', 'UTR9988214451', 'State Bank of India', '•••• 4412'),
('MOTA-2024-88492', 15000, 'Processing', 'UTR8849210041', 'Bank of India', '•••• 8841'),
('MOTA-2024-34821', 25000, 'Failed', 'UTR3482109923', 'Punjab National Bank', '•••• 3482')
ON CONFLICT (utr_number) DO NOTHING;
