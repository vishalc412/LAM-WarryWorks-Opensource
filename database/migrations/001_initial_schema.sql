-- WarryWorks NBFC Loan Management System
-- Database Migration Script v1.0
-- PostgreSQL 16.x
-- Created: 2025-11-18

-- ============================================
-- EXTENSION SETUP
-- ============================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- ENUM TYPES
-- ============================================

CREATE TYPE user_status AS ENUM ('active', 'inactive', 'suspended', 'deleted');
CREATE TYPE customer_status AS ENUM ('active', 'inactive', 'blocked', 'deceased');
CREATE TYPE kyc_status AS ENUM ('pending', 'verified', 'rejected', 'expired');
CREATE TYPE gender_type AS ENUM ('male', 'female', 'other');
CREATE TYPE address_type AS ENUM ('permanent', 'current', 'office', 'other');
CREATE TYPE application_status AS ENUM ('draft', 'submitted', 'under_review', 'verified', 'approved', 'rejected', 'cancelled');
CREATE TYPE loan_status AS ENUM ('pending_disbursement', 'active', 'overdue', 'closed', 'written_off', 'settled');
CREATE TYPE payment_status AS ENUM ('pending', 'processing', 'success', 'failed', 'reversed');
CREATE TYPE payment_mode AS ENUM ('cash', 'cheque', 'online', 'neft', 'rtgs', 'imps', 'upi', 'nach');
CREATE TYPE document_type AS ENUM ('aadhaar', 'pan', 'passport', 'driving_license', 'voter_id', 'bank_statement', 'salary_slip', 'other');
CREATE TYPE collection_status AS ENUM ('new', 'in_progress', 'ptp', 'legal', 'settled', 'written_off');
CREATE TYPE dpd_bucket AS ENUM ('0-30', '31-60', '61-90', '91-180', '180+');

-- ============================================
-- CORE TABLES
-- ============================================

-- Users Table
CREATE TABLE TBL_Users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role_id UUID NOT NULL,
    branch_id UUID,
    status user_status DEFAULT 'active',
    last_login_at TIMESTAMP,
    mfa_enabled BOOLEAN DEFAULT false,
    mfa_secret VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID,
    updated_by UUID
);

-- Roles Table
CREATE TABLE TBL_Roles (
    role_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    role_name VARCHAR(100) UNIQUE NOT NULL,
    role_description TEXT,
    permissions JSONB,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Branches Table
CREATE TABLE TBL_Branches (
    branch_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    branch_code VARCHAR(20) UNIQUE NOT NULL,
    branch_name VARCHAR(200) NOT NULL,
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    pincode VARCHAR(10),
    phone VARCHAR(15),
    email VARCHAR(255),
    manager_user_id UUID,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Customers Table
CREATE TABLE TBL_Customers (
    customer_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_code VARCHAR(50) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender gender_type NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(15) NOT NULL,
    alternate_phone VARCHAR(15),
    pan VARCHAR(10) UNIQUE,
    aadhaar VARCHAR(12) UNIQUE,
    cibil_score INTEGER,
    cibil_fetched_at TIMESTAMP,
    kyc_status kyc_status DEFAULT 'pending',
    customer_status customer_status DEFAULT 'active',
    occupation VARCHAR(100),
    monthly_income DECIMAL(15, 2),
    company_name VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID,
    updated_by UUID
);

-- Customer Addresses Table
CREATE TABLE TBL_Addresses (
    address_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID NOT NULL REFERENCES TBL_Customers(customer_id) ON DELETE CASCADE,
    address_type address_type NOT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    landmark VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    country VARCHAR(100) DEFAULT 'India',
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Loan Products Table
CREATE TABLE TBL_Loan_Products (
    product_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_code VARCHAR(50) UNIQUE NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    product_category VARCHAR(100) NOT NULL, -- Personal, Business, Vehicle, Home, etc.
    min_amount DECIMAL(15, 2) NOT NULL,
    max_amount DECIMAL(15, 2) NOT NULL,
    min_tenure_months INTEGER NOT NULL,
    max_tenure_months INTEGER NOT NULL,
    interest_rate DECIMAL(5, 2) NOT NULL,
    processing_fee_percentage DECIMAL(5, 2) DEFAULT 0,
    processing_fee_fixed DECIMAL(10, 2) DEFAULT 0,
    prepayment_allowed BOOLEAN DEFAULT true,
    prepayment_charges_percentage DECIMAL(5, 2) DEFAULT 0,
    late_payment_penalty_percentage DECIMAL(5, 2) DEFAULT 2,
    min_cibil_score INTEGER DEFAULT 650,
    max_ltv_percentage DECIMAL(5, 2),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Loan Applications Table
CREATE TABLE TBL_Loan_Applications (
    application_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    application_number VARCHAR(50) UNIQUE NOT NULL,
    customer_id UUID NOT NULL REFERENCES TBL_Customers(customer_id),
    product_id UUID NOT NULL REFERENCES TBL_Loan_Products(product_id),
    loan_amount DECIMAL(15, 2) NOT NULL,
    tenure_months INTEGER NOT NULL,
    interest_rate DECIMAL(5, 2) NOT NULL,
    emi_amount DECIMAL(15, 2),
    purpose VARCHAR(255),
    application_status application_status DEFAULT 'draft',
    submitted_at TIMESTAMP,
    verified_at TIMESTAMP,
    approved_at TIMESTAMP,
    rejected_at TIMESTAMP,
    rejection_reason TEXT,
    assigned_to UUID REFERENCES TBL_Users(user_id),
    branch_id UUID REFERENCES TBL_Branches(branch_id),
    cibil_score INTEGER,
    internal_credit_score INTEGER,
    risk_category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES TBL_Users(user_id),
    updated_by UUID REFERENCES TBL_Users(user_id)
);

-- Co-Applicants Table
CREATE TABLE TBL_Co_Applicants (
    co_applicant_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    application_id UUID NOT NULL REFERENCES TBL_Loan_Applications(application_id) ON DELETE CASCADE,
    customer_id UUID REFERENCES TBL_Customers(customer_id),
    relationship VARCHAR(50),
    is_guarantor BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Documents Table
CREATE TABLE TBL_Documents (
    document_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entity_type VARCHAR(50) NOT NULL, -- customer, application, loan
    entity_id UUID NOT NULL,
    document_type document_type NOT NULL,
    document_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size INTEGER,
    mime_type VARCHAR(100),
    is_verified BOOLEAN DEFAULT false,
    verified_at TIMESTAMP,
    verified_by UUID REFERENCES TBL_Users(user_id),
    ocr_data JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Loans Table
CREATE TABLE TBL_Loans (
    loan_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    loan_account_number VARCHAR(50) UNIQUE NOT NULL,
    application_id UUID NOT NULL REFERENCES TBL_Loan_Applications(application_id),
    customer_id UUID NOT NULL REFERENCES TBL_Customers(customer_id),
    product_id UUID NOT NULL REFERENCES TBL_Loan_Products(product_id),
    sanctioned_amount DECIMAL(15, 2) NOT NULL,
    disbursed_amount DECIMAL(15, 2) NOT NULL,
    tenure_months INTEGER NOT NULL,
    interest_rate DECIMAL(5, 2) NOT NULL,
    emi_amount DECIMAL(15, 2) NOT NULL,
    processing_fee DECIMAL(10, 2) DEFAULT 0,
    disbursement_date DATE NOT NULL,
    first_emi_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    outstanding_principal DECIMAL(15, 2) NOT NULL,
    outstanding_interest DECIMAL(15, 2) DEFAULT 0,
    total_outstanding DECIMAL(15, 2) NOT NULL,
    loan_status loan_status DEFAULT 'active',
    dpd INTEGER DEFAULT 0,
    dpd_bucket dpd_bucket,
    last_payment_date DATE,
    next_payment_date DATE,
    closed_date DATE,
    branch_id UUID REFERENCES TBL_Branches(branch_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES TBL_Users(user_id),
    updated_by UUID REFERENCES TBL_Users(user_id)
);

-- Repayment Schedule Table
CREATE TABLE TBL_Repayment_Schedule (
    schedule_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    loan_id UUID NOT NULL REFERENCES TBL_Loans(loan_id) ON DELETE CASCADE,
    emi_number INTEGER NOT NULL,
    due_date DATE NOT NULL,
    emi_amount DECIMAL(15, 2) NOT NULL,
    principal_amount DECIMAL(15, 2) NOT NULL,
    interest_amount DECIMAL(15, 2) NOT NULL,
    opening_balance DECIMAL(15, 2) NOT NULL,
    closing_balance DECIMAL(15, 2) NOT NULL,
    payment_status VARCHAR(50) DEFAULT 'pending',
    paid_amount DECIMAL(15, 2) DEFAULT 0,
    paid_date DATE,
    is_overdue BOOLEAN DEFAULT false,
    penalty_amount DECIMAL(10, 2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(loan_id, emi_number)
);

-- Payments Table
CREATE TABLE TBL_Payments (
    payment_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    payment_reference VARCHAR(100) UNIQUE NOT NULL,
    loan_id UUID NOT NULL REFERENCES TBL_Loans(loan_id),
    customer_id UUID NOT NULL REFERENCES TBL_Customers(customer_id),
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(15, 2) NOT NULL,
    payment_mode payment_mode NOT NULL,
    payment_status payment_status DEFAULT 'pending',
    transaction_id VARCHAR(255),
    bank_reference VARCHAR(255),
    principal_paid DECIMAL(15, 2) DEFAULT 0,
    interest_paid DECIMAL(15, 2) DEFAULT 0,
    penalty_paid DECIMAL(10, 2) DEFAULT 0,
    remarks TEXT,
    reconciled BOOLEAN DEFAULT false,
    reconciled_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES TBL_Users(user_id)
);

-- Collection Cases Table
CREATE TABLE TBL_Collection_Cases (
    case_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_number VARCHAR(50) UNIQUE NOT NULL,
    loan_id UUID NOT NULL REFERENCES TBL_Loans(loan_id),
    customer_id UUID NOT NULL REFERENCES TBL_Customers(customer_id),
    overdue_amount DECIMAL(15, 2) NOT NULL,
    dpd INTEGER NOT NULL,
    dpd_bucket dpd_bucket NOT NULL,
    collection_status collection_status DEFAULT 'new',
    assigned_to UUID REFERENCES TBL_Users(user_id),
    priority VARCHAR(20) DEFAULT 'medium',
    last_contact_date DATE,
    next_follow_up_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP
);

-- Collection Call Logs Table
CREATE TABLE TBL_Collection_Call_Logs (
    log_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    case_id UUID NOT NULL REFERENCES TBL_Collection_Cases(case_id),
    loan_id UUID NOT NULL REFERENCES TBL_Loans(loan_id),
    agent_id UUID NOT NULL REFERENCES TBL_Users(user_id),
    call_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    call_duration INTEGER, -- in seconds
    contact_result VARCHAR(100), -- contacted, not_reachable, switched_off, busy
    customer_response TEXT,
    promised_amount DECIMAL(15, 2),
    promised_date DATE,
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Verification Records Table
CREATE TABLE TBL_Verifications (
    verification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entity_type VARCHAR(50) NOT NULL,
    entity_id UUID NOT NULL,
    verification_type VARCHAR(100) NOT NULL, -- aadhaar, pan, cibil, bank_account
    verification_status VARCHAR(50) DEFAULT 'pending',
    request_data JSONB,
    response_data JSONB,
    verified_at TIMESTAMP,
    error_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES TBL_Users(user_id)
);

-- Notifications Table
CREATE TABLE TBL_Notifications (
    notification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recipient_type VARCHAR(50) NOT NULL, -- customer, user
    recipient_id UUID NOT NULL,
    notification_type VARCHAR(50) NOT NULL, -- sms, email, whatsapp, push
    template_id UUID,
    subject VARCHAR(500),
    message TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    sent_at TIMESTAMP,
    delivered_at TIMESTAMP,
    read_at TIMESTAMP,
    metadata JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Audit Logs Table
CREATE TABLE TBL_Audit_Logs (
    audit_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES TBL_Users(user_id),
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- System Configuration Table
CREATE TABLE TBL_System_Config (
    config_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    config_key VARCHAR(100) UNIQUE NOT NULL,
    config_value TEXT NOT NULL,
    config_type VARCHAR(50), -- string, number, boolean, json
    description TEXT,
    is_encrypted BOOLEAN DEFAULT false,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by UUID REFERENCES TBL_Users(user_id)
);

-- ============================================
-- INDEXES
-- ============================================

-- Users
CREATE INDEX idx_users_email ON TBL_Users(email);
CREATE INDEX idx_users_phone ON TBL_Users(phone);
CREATE INDEX idx_users_role ON TBL_Users(role_id);
CREATE INDEX idx_users_status ON TBL_Users(status);

-- Customers
CREATE INDEX idx_customers_code ON TBL_Customers(customer_code);
CREATE INDEX idx_customers_phone ON TBL_Customers(phone);
CREATE INDEX idx_customers_pan ON TBL_Customers(pan);
CREATE INDEX idx_customers_aadhaar ON TBL_Customers(aadhaar);
CREATE INDEX idx_customers_status ON TBL_Customers(customer_status);
CREATE INDEX idx_customers_name ON TBL_Customers(first_name, last_name);

-- Addresses
CREATE INDEX idx_addresses_customer ON TBL_Addresses(customer_id);
CREATE INDEX idx_addresses_type ON TBL_Addresses(address_type);
CREATE INDEX idx_addresses_pincode ON TBL_Addresses(pincode);

-- Loan Applications
CREATE INDEX idx_applications_number ON TBL_Loan_Applications(application_number);
CREATE INDEX idx_applications_customer ON TBL_Loan_Applications(customer_id);
CREATE INDEX idx_applications_status ON TBL_Loan_Applications(application_status);
CREATE INDEX idx_applications_assigned ON TBL_Loan_Applications(assigned_to);
CREATE INDEX idx_applications_branch ON TBL_Loan_Applications(branch_id);
CREATE INDEX idx_applications_created ON TBL_Loan_Applications(created_at);

-- Loans
CREATE INDEX idx_loans_account ON TBL_Loans(loan_account_number);
CREATE INDEX idx_loans_customer ON TBL_Loans(customer_id);
CREATE INDEX idx_loans_status ON TBL_Loans(loan_status);
CREATE INDEX idx_loans_dpd ON TBL_Loans(dpd);
CREATE INDEX idx_loans_branch ON TBL_Loans(branch_id);
CREATE INDEX idx_loans_next_payment ON TBL_Loans(next_payment_date);

-- Repayment Schedule
CREATE INDEX idx_schedule_loan ON TBL_Repayment_Schedule(loan_id);
CREATE INDEX idx_schedule_due_date ON TBL_Repayment_Schedule(due_date);
CREATE INDEX idx_schedule_payment_status ON TBL_Repayment_Schedule(payment_status);

-- Payments
CREATE INDEX idx_payments_reference ON TBL_Payments(payment_reference);
CREATE INDEX idx_payments_loan ON TBL_Payments(loan_id);
CREATE INDEX idx_payments_customer ON TBL_Payments(customer_id);
CREATE INDEX idx_payments_date ON TBL_Payments(payment_date);
CREATE INDEX idx_payments_status ON TBL_Payments(payment_status);

-- Collection Cases
CREATE INDEX idx_collection_loan ON TBL_Collection_Cases(loan_id);
CREATE INDEX idx_collection_customer ON TBL_Collection_Cases(customer_id);
CREATE INDEX idx_collection_status ON TBL_Collection_Cases(collection_status);
CREATE INDEX idx_collection_assigned ON TBL_Collection_Cases(assigned_to);
CREATE INDEX idx_collection_dpd_bucket ON TBL_Collection_Cases(dpd_bucket);

-- Documents
CREATE INDEX idx_documents_entity ON TBL_Documents(entity_type, entity_id);
CREATE INDEX idx_documents_type ON TBL_Documents(document_type);

-- Audit Logs
CREATE INDEX idx_audit_user ON TBL_Audit_Logs(user_id);
CREATE INDEX idx_audit_entity ON TBL_Audit_Logs(entity_type, entity_id);
CREATE INDEX idx_audit_created ON TBL_Audit_Logs(created_at);

-- ============================================
-- TRIGGERS
-- ============================================

-- Updated timestamp trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to all tables with updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON TBL_Users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON TBL_Customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_addresses_updated_at BEFORE UPDATE ON TBL_Addresses FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_applications_updated_at BEFORE UPDATE ON TBL_Loan_Applications FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_loans_updated_at BEFORE UPDATE ON TBL_Loans FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_schedule_updated_at BEFORE UPDATE ON TBL_Repayment_Schedule FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON TBL_Payments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_documents_updated_at BEFORE UPDATE ON TBL_Documents FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- INITIAL DATA
-- ============================================

-- Insert default roles
INSERT INTO TBL_Roles (role_name, role_description, permissions) VALUES
('System Admin', 'Full system access', '{"all": true}'::jsonb),
('Loan Officer', 'Loan processing and customer management', '{"loans": ["create", "read", "update"], "customers": ["create", "read", "update"]}'::jsonb),
('Credit Manager', 'Credit assessment and approval', '{"loans": ["read", "approve"], "applications": ["read", "approve", "reject"]}'::jsonb),
('Collection Agent', 'Collection management', '{"collection": ["read", "update"], "loans": ["read"]}'::jsonb),
('Branch Manager', 'Branch operations oversight', '{"branch": ["read", "update"], "reports": ["read"]}'::jsonb),
('Finance Manager', 'Disbursement and payment management', '{"disbursement": ["read", "approve"], "payments": ["read", "update"]}'::jsonb);

-- Insert system configurations
INSERT INTO TBL_System_Config (config_key, config_value, config_type, description) VALUES
('default_interest_rate', '12.0', 'number', 'Default interest rate percentage'),
('processing_fee_percentage', '2.0', 'number', 'Default processing fee percentage'),
('late_payment_penalty', '2.0', 'number', 'Late payment penalty percentage per month'),
('min_cibil_score', '650', 'number', 'Minimum CIBIL score for loan approval'),
('max_loan_amount', '5000000', 'number', 'Maximum loan amount in INR'),
('sms_enabled', 'true', 'boolean', 'Enable SMS notifications'),
('email_enabled', 'true', 'boolean', 'Enable email notifications');

-- ============================================
-- COMMENTS
-- ============================================

COMMENT ON TABLE TBL_Users IS 'System users with authentication and role-based access';
COMMENT ON TABLE TBL_Customers IS 'Customer master data with KYC information';
COMMENT ON TABLE TBL_Loan_Applications IS 'Loan application details and workflow status';
COMMENT ON TABLE TBL_Loans IS 'Active loan accounts with repayment tracking';
COMMENT ON TABLE TBL_Payments IS 'Payment transactions and reconciliation';
COMMENT ON TABLE TBL_Collection_Cases IS 'Overdue loan collection workflow';

-- ============================================
-- END OF MIGRATION
-- ============================================
