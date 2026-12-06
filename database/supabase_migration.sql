-- ==============================================================================
-- MoTA Central Scholarship Platform - Complete Unified Schema, RLS & Seed Data
-- Run this in your Supabase SQL Editor:
-- https://supabase.com/dashboard/project/kvkptkctpiubbtoixxpm/sql
-- ==============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 0. ENUM TYPES (For DigiVault & Document Categories)
DO $$ BEGIN
    CREATE TYPE doc_category AS ENUM (
        'CASTE_CERTIFICATE',
        'INCOME_CERTIFICATE',
        'DOMICILE_CERTIFICATE',
        'FEE_RECEIPT',
        'BONAFIDE_CERTIFICATE',
        'MARKSHEET',
        'AADHAAR_NPCI_FORM',
        'BANK_PASSBOOK'
    );
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- ==============================================================================
-- 1. BASE TABLES DEFINITION & SAFE COLUMN EXPANSION
-- ==============================================================================

-- Schemes Master
CREATE TABLE IF NOT EXISTS schemes (
    code VARCHAR(50) PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    max_income_limit NUMERIC(10, 2),
    estimated_benefit_min NUMERIC(10, 2) NOT NULL,
    estimated_benefit_max NUMERIC(10, 2) NOT NULL,
    legacy_source VARCHAR(50) NOT NULL,
    target_education_level VARCHAR(100),
    description TEXT,
    eligible_gender VARCHAR(20) DEFAULT 'ALL',
    created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE schemes
  ADD COLUMN IF NOT EXISTS target_education_level VARCHAR(100),
  ADD COLUMN IF NOT EXISTS description TEXT,
  ADD COLUMN IF NOT EXISTS eligible_gender VARCHAR(20) DEFAULT 'ALL';

-- Institutes Master
CREATE TABLE IF NOT EXISTS institutes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    aishe_code VARCHAR(50) UNIQUE NOT NULL,
    is_top_class_eligible BOOLEAN DEFAULT FALSE,
    district VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    nodal_officer_name VARCHAR(150),
    nodal_officer_phone VARCHAR(20),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Students Master
CREATE TABLE IF NOT EXISTS students (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    apaar_id VARCHAR(50) UNIQUE NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    aadhaar_masked VARCHAR(20) NOT NULL,
    tribe_community VARCHAR(100) NOT NULL,
    is_pvtg BOOLEAN DEFAULT FALSE,
    domicile_state VARCHAR(100) NOT NULL,
    district VARCHAR(100),
    address TEXT,
    pincode VARCHAR(10),
    current_class_or_degree VARCHAR(100) NOT NULL,
    current_institute_id UUID REFERENCES institutes(id),
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(150),
    dob DATE,
    gender VARCHAR(20) DEFAULT 'Male',
    annual_income NUMERIC(10, 2),
    academic_details JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE students
  ADD COLUMN IF NOT EXISTS dob DATE,
  ADD COLUMN IF NOT EXISTS gender VARCHAR(20) DEFAULT 'Male',
  ADD COLUMN IF NOT EXISTS email VARCHAR(150),
  ADD COLUMN IF NOT EXISTS district VARCHAR(100),
  ADD COLUMN IF NOT EXISTS address TEXT,
  ADD COLUMN IF NOT EXISTS pincode VARCHAR(10),
  ADD COLUMN IF NOT EXISTS fcm_token TEXT,
  ADD COLUMN IF NOT EXISTS academic_details JSONB DEFAULT '{}'::jsonb;

-- Applications
CREATE TABLE IF NOT EXISTS applications (
    id VARCHAR(50) PRIMARY KEY,
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    scheme_code VARCHAR(50) NOT NULL REFERENCES schemes(code),
    institute_id UUID NOT NULL REFERENCES institutes(id),
    status VARCHAR(50) NOT NULL DEFAULT 'Submitted',
    current_stage INT NOT NULL DEFAULT 1,
    health_score INT NOT NULL DEFAULT 100,
    sanctioned_amount NUMERIC(10, 2) DEFAULT 0,
    sanction_order_no VARCHAR(100),
    flagged_exception VARCHAR(100),
    legacy_source VARCHAR(50) NOT NULL DEFAULT 'NSP',
    academic_year VARCHAR(20) DEFAULT 'AY 2024–25',
    course_name VARCHAR(150),
    year_of_study VARCHAR(50),
    previous_qualification VARCHAR(100),
    previous_percentage NUMERIC(5, 2),
    day_scholar_or_hosteller VARCHAR(30) DEFAULT 'Day Scholar',
    bank_name VARCHAR(100),
    account_number_masked VARCHAR(50),
    ifsc_code VARCHAR(20),
    applied_at TIMESTAMPTZ DEFAULT NOW(),
    last_updated_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE applications
  ADD COLUMN IF NOT EXISTS academic_year VARCHAR(20) DEFAULT 'AY 2024–25',
  ADD COLUMN IF NOT EXISTS course_name VARCHAR(150),
  ADD COLUMN IF NOT EXISTS year_of_study VARCHAR(50),
  ADD COLUMN IF NOT EXISTS previous_qualification VARCHAR(100),
  ADD COLUMN IF NOT EXISTS previous_percentage NUMERIC(5, 2),
  ADD COLUMN IF NOT EXISTS day_scholar_or_hosteller VARCHAR(30) DEFAULT 'Day Scholar',
  ADD COLUMN IF NOT EXISTS bank_name VARCHAR(100),
  ADD COLUMN IF NOT EXISTS account_number_masked VARCHAR(50),
  ADD COLUMN IF NOT EXISTS ifsc_code VARCHAR(20),
  ADD COLUMN IF NOT EXISTS applied_at TIMESTAMPTZ DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS last_updated_at TIMESTAMPTZ DEFAULT NOW();

-- Scholarship Passports
CREATE TABLE IF NOT EXISTS scholarship_passports (
    student_id UUID PRIMARY KEY REFERENCES students(id) ON DELETE CASCADE,
    identity_verified BOOLEAN DEFAULT FALSE,
    caste_verified BOOLEAN DEFAULT FALSE,
    income_verified BOOLEAN DEFAULT FALSE,
    academic_verified BOOLEAN DEFAULT FALSE,
    institute_verified BOOLEAN DEFAULT FALSE,
    dbt_ready BOOLEAN DEFAULT FALSE,
    total_verified_docs INT DEFAULT 0,
    digilocker_linked BOOLEAN DEFAULT FALSE,
    last_updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_synced_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE scholarship_passports
  ADD COLUMN IF NOT EXISTS last_updated_at TIMESTAMPTZ DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS last_synced_at TIMESTAMPTZ DEFAULT NOW();

-- Student Documents (Supporting both Web Dashboard and Mobile app fields)
CREATE TABLE IF NOT EXISTS student_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    application_id VARCHAR(50) REFERENCES applications(id) ON DELETE SET NULL,
    category doc_category NOT NULL,
    document_name VARCHAR(255) NOT NULL,
    bucket_id VARCHAR(50) DEFAULT 'student-documents',
    file_path TEXT NOT NULL,
    file_size_bytes INT,
    mime_type VARCHAR(100) DEFAULT 'application/pdf',
    is_digilocker_verified BOOLEAN DEFAULT FALSE,
    digilocker_uri TEXT,
    verification_status VARCHAR(50) DEFAULT 'Pending',
    rejection_reason TEXT,
    is_reusable BOOLEAN DEFAULT TRUE,
    issued_date DATE,
    expiry_date DATE,
    uploaded_at TIMESTAMPTZ DEFAULT NOW(),
    verified_at TIMESTAMPTZ,
    verified_by_officer_id UUID
);
ALTER TABLE student_documents
  ADD COLUMN IF NOT EXISTS doc_type VARCHAR(100),
  ADD COLUMN IF NOT EXISTS file_url TEXT,
  ADD COLUMN IF NOT EXISTS verification_source VARCHAR(50) DEFAULT 'DigiLocker',
  ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT TRUE,
  ADD COLUMN IF NOT EXISTS metadata JSONB DEFAULT '{}'::jsonb;

-- Deficiencies (Action Required)
CREATE TABLE IF NOT EXISTS deficiencies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    application_id VARCHAR(50) NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    document_type VARCHAR(100) NOT NULL,
    rejection_reason TEXT NOT NULL,
    action_required_en TEXT NOT NULL,
    action_required_hi TEXT NOT NULL,
    action_required_mr TEXT,
    due_date DATE NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE deficiencies
  ADD COLUMN IF NOT EXISTS action_required_hi TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS action_required_mr TEXT,
  ADD COLUMN IF NOT EXISTS resolved_at TIMESTAMPTZ;

-- Disbursements (DBT Payments)
CREATE TABLE IF NOT EXISTS disbursements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    application_id VARCHAR(50) NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    amount NUMERIC(10, 2) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Processing',
    utr_number VARCHAR(100) UNIQUE NOT NULL,
    bank_name VARCHAR(100) NOT NULL,
    account_masked VARCHAR(50) NOT NULL,
    failure_reason TEXT,
    settled_at TIMESTAMPTZ DEFAULT NOW()
);

-- Student Notifications
CREATE TABLE IF NOT EXISTS student_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    application_id VARCHAR(50) REFERENCES applications(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'info',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE student_notifications
  ADD COLUMN IF NOT EXISTS is_pushed BOOLEAN DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS action_type VARCHAR(100),
  ADD COLUMN IF NOT EXISTS action_payload JSONB DEFAULT '{}'::jsonb;

-- JAGO AI Assistant Chat History
CREATE TABLE IF NOT EXISTS jago_chat_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID REFERENCES students(id) ON DELETE CASCADE,
    language_code VARCHAR(10) DEFAULT 'EN',
    query_text TEXT NOT NULL,
    response_text TEXT NOT NULL,
    intent_detected VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Verification Exceptions (Officer Queue)
CREATE TABLE IF NOT EXISTS verification_exceptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    application_id VARCHAR(50) NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    attribute_name VARCHAR(100) NOT NULL,
    source_system VARCHAR(100) NOT NULL,
    application_value TEXT NOT NULL,
    verified_source_value TEXT NOT NULL,
    mismatch_type VARCHAR(50) DEFAULT 'Minor Mismatch',
    officer_resolution VARCHAR(50) DEFAULT 'Pending Review',
    assigned_officer_id UUID,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Coverage Gap Detection
CREATE TABLE IF NOT EXISTS coverage_gaps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    apaar_id VARCHAR(50) UNIQUE NOT NULL,
    student_name VARCHAR(150) NOT NULL,
    school_name VARCHAR(255) NOT NULL,
    udise_code VARCHAR(50) NOT NULL,
    class_grade VARCHAR(50) NOT NULL,
    district VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    risk_level VARCHAR(20) DEFAULT 'High',
    potential_scheme_code VARCHAR(50) REFERENCES schemes(code),
    is_outreach_sent BOOLEAN DEFAULT FALSE,
    contact_phone VARCHAR(20),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Audit Logs
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    action VARCHAR(150) NOT NULL,
    actor_name VARCHAR(150) NOT NULL,
    actor_role VARCHAR(50) NOT NULL,
    target_id VARCHAR(100),
    details TEXT,
    status VARCHAR(50) DEFAULT 'Completed',
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 2. ENABLE ROW-LEVEL SECURITY & POLICIES FOR PUBLIC / ANON ACCESS
-- ==============================================================================

DO $$
DECLARE
    t text;
BEGIN
    FOR t IN 
        SELECT table_name 
        FROM information_schema.tables 
        WHERE table_schema = 'public' 
          AND table_type = 'BASE TABLE'
    LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', t);
        EXECUTE format('DROP POLICY IF EXISTS "Allow public read" ON public.%I;', t);
        EXECUTE format('CREATE POLICY "Allow public read" ON public.%I FOR SELECT TO public USING (true);', t);
        
        EXECUTE format('DROP POLICY IF EXISTS "Allow public insert" ON public.%I;', t);
        EXECUTE format('CREATE POLICY "Allow public insert" ON public.%I FOR INSERT TO public WITH CHECK (true);', t);
        
        EXECUTE format('DROP POLICY IF EXISTS "Allow public update" ON public.%I;', t);
        EXECUTE format('CREATE POLICY "Allow public update" ON public.%I FOR UPDATE TO public USING (true);', t);
    END LOOP;
END $$;

-- ==============================================================================
-- 3. ENABLE SUPABASE REALTIME REPLICATION
-- ==============================================================================

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE 
      applications, 
      deficiencies, 
      disbursements, 
      student_documents,
      student_notifications,
      jago_chat_history,
      scholarship_passports,
      coverage_gaps;
EXCEPTION
    WHEN duplicate_object THEN NULL;
    WHEN others THEN NULL;
END $$;

-- ==============================================================================
-- 4. INSERT RICH SEED DATA
-- ==============================================================================

-- Schemes
INSERT INTO schemes (code, name, max_income_limit, estimated_benefit_min, estimated_benefit_max, legacy_source, target_education_level, description) VALUES
('PRE_MATRIC', 'Pre-Matric Scholarship for ST Students', 250000, 3500, 7000, 'NSP', 'Class 9-10', 'Financial support for tribal students in secondary school to minimize dropout rates.'),
('PMS_ST', 'Post-Matric Scholarship for ST Students', 250000, 15000, 25000, 'NSP', 'Class 11 to PG', 'Comprehensive tuition and maintenance allowance for post-secondary and higher education.'),
('TOP_CLASS', 'Top Class Education Scheme for ST Students', 600000, 25000, 100000, 'NSP', 'Premier Institutes (IIT/NIT/IIM)', 'Full tuition support and living stipends for notified premier institutions.'),
('NFST', 'National Fellowship for Higher Education of ST Students', NULL, 31000, 35000, 'SFMP_CANARA', 'M.Phil & Ph.D.', 'Direct fellowships for tribal scholars pursuing advanced research degrees.'),
('NOS', 'National Overseas Scholarship for ST Students', 800000, 500000, 2500000, 'NOS_STANDALONE', 'Masters & Ph.D. Abroad', 'International scholarship covering overseas tuition, travel, and living stipends.')
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  max_income_limit = EXCLUDED.max_income_limit,
  estimated_benefit_min = EXCLUDED.estimated_benefit_min,
  estimated_benefit_max = EXCLUDED.estimated_benefit_max,
  target_education_level = EXCLUDED.target_education_level,
  description = EXCLUDED.description;

-- Institutes
INSERT INTO institutes (id, name, aishe_code, is_top_class_eligible, district, state, nodal_officer_name, nodal_officer_phone) VALUES
('11111111-1111-1111-1111-111111111111', 'NIT Jamshedpur', 'U-0205', TRUE, 'Ranchi', 'Jharkhand', 'Dr. P. K. Soren', '+91 94311-54321'),
('22222222-2222-2222-2222-222222222222', 'IIT Indore', 'U-0012', TRUE, 'Mandla', 'Madhya Pradesh', 'Prof. Rajesh Sharma', '+91 98260-12345'),
('33333333-3333-3333-3333-333333333333', 'Utkal University', 'U-0355', FALSE, 'Sundargarh', 'Odisha', 'Dr. B. K. Patra', '+91 94370-98765'),
('44444444-4444-4444-4444-444444444444', 'Government Tribal Higher Secondary School', 'S-0941', FALSE, 'Nandurbar', 'Maharashtra', 'Shri A. V. Padvi', '+91 98231-10022')
ON CONFLICT (id) DO NOTHING;

-- Students (Supporting Kunal Lingayat and Ananya Birsa Munda profiles)
INSERT INTO students (id, apaar_id, full_name, aadhaar_masked, tribe_community, is_pvtg, domicile_state, district, address, pincode, current_class_or_degree, current_institute_id, phone, email, dob, gender, annual_income, academic_details) VALUES
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'AP-9921-2024', 'Kunal Lingayat', '•••• •••• 9921', 'Lingayat', FALSE, 'Maharashtra', 'Nashik', '123 Main Street, Nashik', '422001', 'B.Tech CSE (1st Year)', '44444444-4444-4444-4444-444444444444', '+91 98765-43210', 'kunal.lingayat@example.com', '2005-08-14', 'Male', 150000, 
'{"ssc_board": "Maharashtra State Board", "ssc_percentage": 92.4, "hsc_board": "Maharashtra State Board", "hsc_percentage": 88.5, "school_name": "Jawahar Navodaya Vidyalaya, Nashik", "college_name": "Government College of Engineering, Pune", "mht_cet_percentile": 96.5, "jee_mains_percentile": 94.2}'::jsonb),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'AP-8849-2024', 'Ananya Birsa Munda', '•••• •••• 8849', 'Munda Tribe', FALSE, 'Jharkhand', 'Ranchi', 'Village Hesag, Hatia, Ranchi', '834003', 'B.Tech Civil (Sem 3)', '11111111-1111-1111-1111-111111111111', '+91 98765-43211', 'ananya.munda@nitjsr.ac.in', '2004-06-15', 'Female', 180000, '{}'::jsonb),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'AP-3482-2024', 'Sunil Mankur Gond', '•••• •••• 3482', 'Gond Tribe', FALSE, 'Madhya Pradesh', 'Mandla', 'Ward 4, Bichhiya, Mandla', '481661', 'B.Tech CSE (Year 1)', '22222222-2222-2222-2222-222222222222', '+91 87654-32109', 'sunil.gond@iiti.ac.in', '2005-08-20', 'Male', 220000, '{}'::jsonb),
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'AP-5189-2024', 'Meena Oraon', '•••• •••• 5189', 'Oraon Tribe', FALSE, 'Odisha', 'Sundargarh', 'Rajgangpur Road, Sundargarh', '770017', 'Ph.D Anthropology', '33333333-3333-3333-3333-333333333333', '+91 76543-21098', 'meena.oraon@utkal.ac.in', '2000-03-11', 'Female', 140000, '{}'::jsonb)
ON CONFLICT (id) DO UPDATE SET
  full_name = EXCLUDED.full_name,
  phone = EXCLUDED.phone,
  district = EXCLUDED.district,
  annual_income = EXCLUDED.annual_income,
  academic_details = EXCLUDED.academic_details;

-- Applications
INSERT INTO applications (id, student_id, scheme_code, institute_id, status, current_stage, health_score, sanctioned_amount, sanction_order_no, flagged_exception, legacy_source, academic_year, course_name, year_of_study, bank_name, account_number_masked, ifsc_code) VALUES
('MOTA-2024-08172', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'PMS_ST', '44444444-4444-4444-4444-444444444444', 'Under Verification', 3, 90, 20000, 'MoTA/PMS/2024/817', 'DigiLocker Verified', 'NSP', 'AY 2024–25', 'Class 12 Science (Higher Secondary)', '12th Standard', 'State Bank of India', '•••• •••• 9921', 'SBIN0001245'),
('MOTA-2024-88492', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'PMS_ST', '11111111-1111-1111-1111-111111111111', 'Under Verification', 3, 90, 15000, 'MoTA/PMS/2024/771', 'DigiLocker Verified', 'NSP', 'AY 2024–25', 'B.Tech Civil Engineering', '2nd Year (Semester 3)', 'Bank of India', '•••• •••• 8841', 'BKID0004910'),
('MOTA-2024-34821', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'TOP_CLASS', '22222222-2222-2222-2222-222222222222', 'Under Verification', 2, 70, 25000, 'MoTA/TC/2024/104', 'Income Discrepancy', 'NSP', 'AY 2024–25', 'B.Tech Computer Science', '1st Year (Semester 1)', 'Punjab National Bank', '•••• •••• 3482', 'PUNB0123400'),
('MOTA-2024-51892', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'NFST', '33333333-3333-3333-3333-333333333333', 'Sanctioned', 4, 100, 20000, 'MoTA/NFST/2024/044', 'Officer Cleared', 'SFMP_CANARA', 'AY 2024–25', 'Ph.D Anthropology', 'Year 2', 'State Bank of India', '•••• •••• 4412', 'SBIN0000438')
ON CONFLICT (id) DO UPDATE SET
  status = EXCLUDED.status,
  current_stage = EXCLUDED.current_stage,
  health_score = EXCLUDED.health_score,
  sanctioned_amount = EXCLUDED.sanctioned_amount;

-- Passports
INSERT INTO scholarship_passports (student_id, identity_verified, caste_verified, income_verified, academic_verified, institute_verified, dbt_ready, total_verified_docs, digilocker_linked) VALUES
('dddddddd-dddd-dddd-dddd-dddddddddddd', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, 7, TRUE),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, 8, TRUE),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', TRUE, TRUE, FALSE, TRUE, TRUE, FALSE, 5, TRUE),
('cccccccc-cccc-cccc-cccc-cccccccccccc', TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, 9, TRUE)
ON CONFLICT (student_id) DO UPDATE SET
  identity_verified = EXCLUDED.identity_verified,
  caste_verified = EXCLUDED.caste_verified,
  dbt_ready = EXCLUDED.dbt_ready;

-- Verified Student Documents (Populates category, document_name, file_path matching both Web Dashboard & Mobile App)
INSERT INTO student_documents (
  student_id, 
  application_id, 
  category, 
  document_name, 
  file_path, 
  is_digilocker_verified, 
  verification_status
) VALUES
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'AADHAAR_NPCI_FORM', 'Aadhaar Card (Masked)', 'https://digilocker.gov.in/doc/aadhaar_9921.pdf', TRUE, 'Verified'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'CASTE_CERTIFICATE', 'Scheduled Tribe Certificate', 'https://digilocker.gov.in/doc/caste_st_9921.pdf', TRUE, 'Verified'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'INCOME_CERTIFICATE', 'Income Certificate (FY 2024-25)', 'https://digilocker.gov.in/doc/income_9921.pdf', TRUE, 'Verified'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'MARKSHEET', 'Class 10 Board Marksheet', 'https://digilocker.gov.in/doc/marksheet_10_9921.pdf', TRUE, 'Verified'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'BONAFIDE_CERTIFICATE', 'College Bonafide Certificate', 'https://digilocker.gov.in/doc/bonafide_9921.pdf', TRUE, 'Verified'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'BANK_PASSBOOK', 'Bank Passbook & NPCI Mandate', 'https://digilocker.gov.in/doc/bank_9921.pdf', TRUE, 'Verified'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'MOTA-2024-88492', 'AADHAAR_NPCI_FORM', 'Aadhaar Card (Masked)', 'https://digilocker.gov.in/doc/aadhaar_8849.pdf', TRUE, 'Verified'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'MOTA-2024-88492', 'CASTE_CERTIFICATE', 'ST Caste Certificate (Munda)', 'https://digilocker.gov.in/doc/caste_8849.pdf', TRUE, 'Verified')
ON CONFLICT DO NOTHING;

-- Deficiencies
INSERT INTO deficiencies (application_id, document_type, rejection_reason, action_required_en, action_required_hi, due_date, status) VALUES
('MOTA-2024-08172', 'Income Certificate', 'Certificate expired on 31-03-2024. Current financial year 2024–25 required.', 'Please upload fresh Income Certificate valid for FY 2024–25 via DigiVault or Tehsil portal.', 'कृपया डिजीवॉल्ट या तहसील पोर्टल के माध्यम से वित्तीय वर्ष 2024-25 के लिए वैध नया आय प्रमाण पत्र अपलोड करें।', CURRENT_DATE + INTERVAL '7 days', 'Pending'),
('MOTA-2024-88492', 'Income Certificate', 'Certificate expired on 31-03-2024. Current financial year required.', 'Please upload fresh Income Certificate valid for FY 2024–25 via DigiVault or Tehsil portal.', 'कृपया डिजीवॉल्ट या तहसील पोर्टल के माध्यम से वित्तीय वर्ष 2024-25 के लिए वैध नया आय प्रमाण पत्र अपलोड करें।', CURRENT_DATE + INTERVAL '7 days', 'Pending')
ON CONFLICT DO NOTHING;

-- Notifications
INSERT INTO student_notifications (student_id, application_id, title, message, type) VALUES
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'Action Required: Income Certificate', 'DTWO Nandurbar has requested an updated income certificate for FY 2024-25.', 'alert'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'Aadhaar Seeded & Active for DBT', 'Your State Bank of India account is successfully seeded with NPCI for DBT direct release.', 'success'),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'MOTA-2024-08172', 'Application Stage 3: Verification in Progress', 'Institute level verification passed. Nodal Welfare Officer review underway.', 'info'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'MOTA-2024-88492', 'Action Required: Income Certificate', 'DTWO has requested an updated income certificate for FY 2024-25.', 'alert'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'MOTA-2024-88492', 'Aadhaar Seeded & Active', 'Your Bank of India account is successfully seeded with NPCI for DBT release.', 'success')
ON CONFLICT DO NOTHING;

-- Disbursements
INSERT INTO disbursements (application_id, amount, status, utr_number, bank_name, account_masked) VALUES
('MOTA-2024-51892', 20000, 'Success', 'UTR9988214451', 'State Bank of India', '•••• 4412'),
('MOTA-2024-08172', 20000, 'Processing', 'UTR8849210041', 'State Bank of India', '•••• 9921'),
('MOTA-2024-88492', 15000, 'Processing', 'UTR8849210042', 'Bank of India', '•••• 8841'),
('MOTA-2024-34821', 25000, 'Failed', 'UTR3482109923', 'Punjab National Bank', '•••• 3482')
ON CONFLICT (utr_number) DO NOTHING;

-- Coverage Gaps
INSERT INTO coverage_gaps (apaar_id, student_name, school_name, udise_code, class_grade, district, state, risk_level, potential_scheme_code, is_outreach_sent, contact_phone) VALUES
('AP-9921-001', 'Karan Birsa Munda', 'Govt High School Khunti', '201902001', 'Class 10', 'Khunti', 'Jharkhand', 'High', 'PRE_MATRIC', FALSE, '+91 94311-XXXXX'),
('AP-8832-004', 'Pooja Mankur Gond', 'EMRS Mandla Central', '231405002', 'Class 12', 'Mandla', 'Madhya Pradesh', 'High', 'PMS_ST', FALSE, '+91 98260-XXXXX'),
('AP-7741-009', 'Ramesh Kumar Oraon', 'Sundargarh Model College', '210508003', 'Undergraduate', 'Sundargarh', 'Odisha', 'Low', 'TOP_CLASS', TRUE, '+91 76543-XXXXX')
ON CONFLICT (apaar_id) DO NOTHING;

-- Audit Logs
INSERT INTO audit_logs (action, actor_name, actor_role, details, status) VALUES
('Sanction Released', 'Shri R. Sharma, IAS', 'Nodal Verification Officer', 'Batch #12 released to APBS gateway for automated credit.', 'Completed'),
('Return Notification', 'NPCI Gateway', 'APBS Clearing System', '1 account returned with dormant status. SMS triggered.', 'Warning'),
('Certificate Verified', 'DigiLocker API', 'API Setu Gateway', 'Automated verification cleared for applicant ST-2024-001.', 'Completed');

-- ==============================================================================
-- 5. DYNAMIC WEBHOOK TRIGGERS FOR ALL MOTA WEB DASHBOARD PROCESSES
-- Dispatches notifications whenever an officer in web-dashboard updates an application,
-- flags a deficiency, verifies a document, or settles a disbursement.
-- ==============================================================================

-- Trigger on 'applications' (Stage updates, Sanctions, Approvals, Exceptions)
DROP TRIGGER IF EXISTS tr_notify_application_update ON applications;
CREATE TRIGGER tr_notify_application_update
AFTER UPDATE ON applications
FOR EACH ROW
EXECUTE FUNCTION supabase_functions.http_request(
  'https://kvkptkctpiubbtoixxpm.supabase.co/functions/v1/notify-student',
  'POST',
  '{"Content-type":"application/json","Authorization":"Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt2a3B0a2N0cGl1YmJ0b2l4eHBtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA1MjQwMzYsImV4cCI6MjEwNjEwMDAzNn0.newqwahOjEYwENR1ikOiEnuCMnTkgvExdmfQ5e4jysM"}',
  '{}',
  5000
);

-- Trigger on 'deficiencies' (Action Required, Document Correction, Deficiency Cleared)
DROP TRIGGER IF EXISTS tr_notify_deficiency ON deficiencies;
CREATE TRIGGER tr_notify_deficiency
AFTER INSERT OR UPDATE ON deficiencies
FOR EACH ROW
EXECUTE FUNCTION supabase_functions.http_request(
  'https://kvkptkctpiubbtoixxpm.supabase.co/functions/v1/notify-student',
  'POST',
  '{"Content-type":"application/json","Authorization":"Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt2a3B0a2N0cGl1YmJ0b2l4eHBtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA1MjQwMzYsImV4cCI6MjEwNjEwMDAzNn0.newqwahOjEYwENR1ikOiEnuCMnTkgvExdmfQ5e4jysM"}',
  '{}',
  5000
);

-- Trigger on 'student_documents' (Officer Verifies or Rejects a Document in DigiVault)
DROP TRIGGER IF EXISTS tr_notify_document_verification ON student_documents;
CREATE TRIGGER tr_notify_document_verification
AFTER UPDATE ON student_documents
FOR EACH ROW
EXECUTE FUNCTION supabase_functions.http_request(
  'https://kvkptkctpiubbtoixxpm.supabase.co/functions/v1/notify-student',
  'POST',
  '{"Content-type":"application/json","Authorization":"Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt2a3B0a2N0cGl1YmJ0b2l4eHBtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA1MjQwMzYsImV4cCI6MjEwNjEwMDAzNn0.newqwahOjEYwENR1ikOiEnuCMnTkgvExdmfQ5e4jysM"}',
  '{}',
  5000
);

-- Trigger on 'disbursements' (DBT Payment releases & APBS settling)
DROP TRIGGER IF EXISTS tr_notify_disbursement ON disbursements;
CREATE TRIGGER tr_notify_disbursement
AFTER INSERT OR UPDATE ON disbursements
FOR EACH ROW
EXECUTE FUNCTION supabase_functions.http_request(
  'https://kvkptkctpiubbtoixxpm.supabase.co/functions/v1/notify-student',
  'POST',
  '{"Content-type":"application/json","Authorization":"Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt2a3B0a2N0cGl1YmJ0b2l4eHBtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA1MjQwMzYsImV4cCI6MjEwNjEwMDAzNn0.newqwahOjEYwENR1ikOiEnuCMnTkgvExdmfQ5e4jysM"}',
  '{}',
  5000
);

