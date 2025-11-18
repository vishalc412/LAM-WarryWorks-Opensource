-- WarryWorks NBFC Loan Management System
-- Seed Data Script
-- PostgreSQL 16.x

-- ============================================
-- SAMPLE DATA FOR DEVELOPMENT/TESTING
-- ============================================

-- Insert Sample Branches
INSERT INTO TBL_Branches (branch_code, branch_name, address, city, state, pincode, phone, email, is_active) VALUES
('BR001', 'Mumbai Head Office', 'Plot No. 123, BKC', 'Mumbai', 'Maharashtra', '400051', '02212345678', 'mumbai@warryworks.com', true),
('BR002', 'Delhi Branch', 'Connaught Place', 'New Delhi', 'Delhi', '110001', '01123456789', 'delhi@warryworks.com', true),
('BR003', 'Bangalore Branch', 'MG Road', 'Bangalore', 'Karnataka', '560001', '08012345678', 'bangalore@warryworks.com', true),
('BR004', 'Pune Branch', 'FC Road', 'Pune', 'Maharashtra', '411004', '02067890123', 'pune@warryworks.com', true);

-- Insert Sample Admin User (password: Admin@123 - hashed with bcrypt)
INSERT INTO TBL_Users (username, email, phone, password_hash, first_name, last_name, role_id, status) VALUES
('admin', 'admin@warryworks.com', '9876543210', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYIEXU3PZKG', 'System', 'Admin',
 (SELECT role_id FROM TBL_Roles WHERE role_name = 'System Admin'), 'active');

-- Insert Sample Loan Products
INSERT INTO TBL_Loan_Products (
    product_code, product_name, product_category,
    min_amount, max_amount, min_tenure_months, max_tenure_months,
    interest_rate, processing_fee_percentage, prepayment_allowed,
    prepayment_charges_percentage, late_payment_penalty_percentage,
    min_cibil_score, is_active
) VALUES
('PL001', 'Personal Loan Standard', 'Personal Loan', 50000, 500000, 6, 60, 12.50, 2.00, true, 2.00, 2.00, 650, true),
('PL002', 'Personal Loan Premium', 'Personal Loan', 100000, 1000000, 12, 60, 11.00, 1.50, true, 1.00, 2.00, 750, true),
('BL001', 'Business Loan SME', 'Business Loan', 100000, 2000000, 12, 84, 13.50, 2.50, true, 3.00, 2.50, 700, true),
('VL001', 'Vehicle Loan Two Wheeler', 'Vehicle Loan', 25000, 200000, 12, 36, 10.50, 1.00, true, 4.00, 2.00, 650, true),
('VL002', 'Vehicle Loan Four Wheeler', 'Vehicle Loan', 100000, 1500000, 12, 84, 9.50, 1.00, true, 4.00, 2.00, 700, true),
('HL001', 'Home Loan', 'Home Loan', 500000, 10000000, 60, 300, 8.50, 0.50, true, 2.00, 2.00, 750, true);

-- Insert Sample Customers
INSERT INTO TBL_Customers (
    customer_code, first_name, middle_name, last_name,
    date_of_birth, gender, email, phone, alternate_phone,
    pan, aadhaar, occupation, monthly_income,
    company_name, kyc_status, customer_status
) VALUES
('CUST0001', 'Rajesh', 'Kumar', 'Sharma', '1985-05-15', 'male', 'rajesh.sharma@email.com', '9876543211', '9876543212', 'ABCDE1234F', '123456789012', 'Salaried', 75000, 'Tech Corp Pvt Ltd', 'verified', 'active'),
('CUST0002', 'Priya', NULL, 'Patel', '1990-08-22', 'female', 'priya.patel@email.com', '9876543213', NULL, 'BCDEF2345G', '234567890123', 'Self Employed', 120000, 'Patel Traders', 'verified', 'active'),
('CUST0003', 'Amit', 'Singh', 'Verma', '1988-12-10', 'male', 'amit.verma@email.com', '9876543214', '9876543215', 'CDEFG3456H', '345678901234', 'Salaried', 95000, 'Global Services Ltd', 'verified', 'active'),
('CUST0004', 'Sneha', NULL, 'Reddy', '1992-03-25', 'female', 'sneha.reddy@email.com', '9876543216', NULL, 'DEFGH4567I', '456789012345', 'Professional', 150000, 'Reddy & Associates', 'pending', 'active'),
('CUST0005', 'Vikram', 'Mohan', 'Nair', '1987-07-18', 'male', 'vikram.nair@email.com', '9876543217', '9876543218', 'EFGHI5678J', '567890123456', 'Business', 200000, 'Nair Enterprises', 'verified', 'active');

-- Insert Sample Customer Addresses
INSERT INTO TBL_Addresses (customer_id, address_type, address_line1, address_line2, landmark, city, state, pincode, is_primary) VALUES
((SELECT customer_id FROM TBL_Customers WHERE customer_code = 'CUST0001'), 'permanent', 'Flat 101, Sunrise Apartments', 'Andheri West', 'Near Metro Station', 'Mumbai', 'Maharashtra', '400058', true),
((SELECT customer_id FROM TBL_Customers WHERE customer_code = 'CUST0001'), 'current', 'Flat 101, Sunrise Apartments', 'Andheri West', 'Near Metro Station', 'Mumbai', 'Maharashtra', '400058', false),
((SELECT customer_id FROM TBL_Customers WHERE customer_code = 'CUST0002'), 'permanent', 'House No. 45, Satellite Road', NULL, 'Opposite HDFC Bank', 'Ahmedabad', 'Gujarat', '380015', true),
((SELECT customer_id FROM TBL_Customers WHERE customer_code = 'CUST0003'), 'permanent', 'Plot 23, Sector 62', NULL, 'Near DLF Phase 2', 'Gurugram', 'Haryana', '122002', true),
((SELECT customer_id FROM TBL_Customers WHERE customer_code = 'CUST0004'), 'permanent', 'Villa 12, Prestige Layout', 'Whitefield', 'Behind Forum Mall', 'Bangalore', 'Karnataka', '560066', true),
((SELECT customer_id FROM TBL_Customers WHERE customer_code = 'CUST0005'), 'permanent', 'House 456, MG Road', 'Kochi', 'Near Oberon Mall', 'Kochi', 'Kerala', '682016', true);

-- ============================================
-- VIEWS FOR REPORTING
-- ============================================

-- Active Loans Portfolio View
CREATE OR REPLACE VIEW VW_Active_Loans AS
SELECT
    l.loan_id,
    l.loan_account_number,
    c.customer_code,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.phone AS customer_phone,
    p.product_name,
    l.sanctioned_amount,
    l.disbursed_amount,
    l.outstanding_principal,
    l.outstanding_interest,
    l.total_outstanding,
    l.emi_amount,
    l.tenure_months,
    l.interest_rate,
    l.disbursement_date,
    l.next_payment_date,
    l.dpd,
    l.dpd_bucket,
    l.loan_status,
    b.branch_name
FROM TBL_Loans l
JOIN TBL_Customers c ON l.customer_id = c.customer_id
JOIN TBL_Loan_Products p ON l.product_id = p.product_id
LEFT JOIN TBL_Branches b ON l.branch_id = b.branch_id
WHERE l.loan_status IN ('active', 'overdue');

-- Overdue Loans View
CREATE OR REPLACE VIEW VW_Overdue_Loans AS
SELECT
    l.loan_id,
    l.loan_account_number,
    c.customer_code,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.phone AS customer_phone,
    c.email AS customer_email,
    l.total_outstanding,
    l.dpd,
    l.dpd_bucket,
    l.next_payment_date,
    cc.case_id,
    cc.collection_status,
    u.first_name || ' ' || u.last_name AS assigned_agent
FROM TBL_Loans l
JOIN TBL_Customers c ON l.customer_id = c.customer_id
LEFT JOIN TBL_Collection_Cases cc ON l.loan_id = cc.loan_id AND cc.collection_status != 'closed'
LEFT JOIN TBL_Users u ON cc.assigned_to = u.user_id
WHERE l.dpd > 0
ORDER BY l.dpd DESC;

-- Customer 360 View
CREATE OR REPLACE VIEW VW_Customer_360 AS
SELECT
    c.customer_id,
    c.customer_code,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.phone,
    c.pan,
    c.cibil_score,
    c.monthly_income,
    c.customer_status,
    COUNT(DISTINCT l.loan_id) AS total_loans,
    SUM(CASE WHEN l.loan_status = 'active' THEN 1 ELSE 0 END) AS active_loans,
    SUM(CASE WHEN l.loan_status = 'closed' THEN 1 ELSE 0 END) AS closed_loans,
    SUM(CASE WHEN l.loan_status = 'active' THEN l.total_outstanding ELSE 0 END) AS total_outstanding,
    MAX(l.disbursement_date) AS last_loan_date,
    MAX(p.payment_date) AS last_payment_date
FROM TBL_Customers c
LEFT JOIN TBL_Loans l ON c.customer_id = l.customer_id
LEFT JOIN TBL_Payments p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name,
         c.email, c.phone, c.pan, c.cibil_score, c.monthly_income, c.customer_status;

-- ============================================
-- STORED PROCEDURES
-- ============================================

-- Calculate EMI Amount
CREATE OR REPLACE FUNCTION calculate_emi(
    p_principal DECIMAL,
    p_rate DECIMAL,
    p_tenure INTEGER
) RETURNS DECIMAL AS $$
DECLARE
    v_monthly_rate DECIMAL;
    v_emi DECIMAL;
BEGIN
    v_monthly_rate := p_rate / (12 * 100);

    IF v_monthly_rate = 0 THEN
        v_emi := p_principal / p_tenure;
    ELSE
        v_emi := p_principal * v_monthly_rate *
                 POWER(1 + v_monthly_rate, p_tenure) /
                 (POWER(1 + v_monthly_rate, p_tenure) - 1);
    END IF;

    RETURN ROUND(v_emi, 2);
END;
$$ LANGUAGE plpgsql;

-- Generate Loan Account Number
CREATE OR REPLACE FUNCTION generate_loan_account_number()
RETURNS VARCHAR AS $$
DECLARE
    v_sequence INTEGER;
    v_account_number VARCHAR;
BEGIN
    SELECT COUNT(*) + 1 INTO v_sequence FROM TBL_Loans;
    v_account_number := 'LN' || TO_CHAR(CURRENT_DATE, 'YYYYMM') || LPAD(v_sequence::TEXT, 6, '0');
    RETURN v_account_number;
END;
$$ LANGUAGE plpgsql;

-- Update Loan DPD
CREATE OR REPLACE FUNCTION update_loan_dpd()
RETURNS VOID AS $$
BEGIN
    UPDATE TBL_Loans
    SET dpd = CASE
        WHEN next_payment_date < CURRENT_DATE THEN
            EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER
        ELSE 0
    END,
    dpd_bucket = CASE
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER BETWEEN 0 AND 30 THEN '0-30'::dpd_bucket
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER BETWEEN 31 AND 60 THEN '31-60'::dpd_bucket
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER BETWEEN 61 AND 90 THEN '61-90'::dpd_bucket
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER BETWEEN 91 AND 180 THEN '91-180'::dpd_bucket
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER > 180 THEN '180+'::dpd_bucket
        ELSE NULL
    END,
    loan_status = CASE
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - next_payment_date))::INTEGER > 0 THEN 'overdue'::loan_status
        ELSE loan_status
    END
    WHERE loan_status = 'active' OR loan_status = 'overdue';
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- COMMENTS
-- ============================================

COMMENT ON FUNCTION calculate_emi IS 'Calculate monthly EMI using reducing balance method';
COMMENT ON FUNCTION generate_loan_account_number IS 'Generate unique loan account number';
COMMENT ON FUNCTION update_loan_dpd IS 'Update DPD (Days Past Due) for all active loans';

COMMENT ON VIEW VW_Active_Loans IS 'Portfolio view of all active and overdue loans';
COMMENT ON VIEW VW_Overdue_Loans IS 'Collection view of overdue loans with agent assignment';
COMMENT ON VIEW VW_Customer_360 IS 'Comprehensive customer view with loan summary';

-- ============================================
-- END OF SEED DATA
-- ============================================
