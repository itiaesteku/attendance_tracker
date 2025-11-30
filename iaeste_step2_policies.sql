-- STEP 2: Security Policies
-- Run this after Step 1 succeeds

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE interns ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any
DROP POLICY IF EXISTS "Allow read access to users" ON users;
DROP POLICY IF EXISTS "Allow read access to interns" ON interns;
DROP POLICY IF EXISTS "Allow read access to attendance" ON attendance;
DROP POLICY IF EXISTS "Allow insert to interns" ON interns;
DROP POLICY IF EXISTS "Allow update to interns" ON interns;
DROP POLICY IF EXISTS "Allow delete to interns" ON interns;
DROP POLICY IF EXISTS "Allow insert to attendance" ON attendance;
DROP POLICY IF EXISTS "Allow update to attendance" ON attendance;
DROP POLICY IF EXISTS "Allow delete to attendance" ON attendance;

-- Create policies
CREATE POLICY "Allow read access to users" ON users FOR SELECT USING (true);
CREATE POLICY "Allow read access to interns" ON interns FOR SELECT USING (true);
CREATE POLICY "Allow read access to attendance" ON attendance FOR SELECT USING (true);

CREATE POLICY "Allow insert to interns" ON interns FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update to interns" ON interns FOR UPDATE USING (true);
CREATE POLICY "Allow delete to interns" ON interns FOR DELETE USING (true);

CREATE POLICY "Allow insert to attendance" ON attendance FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update to attendance" ON attendance FOR UPDATE USING (true);
CREATE POLICY "Allow delete to attendance" ON attendance FOR DELETE USING (true);
