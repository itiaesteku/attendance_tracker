-- IAESTE Attendance Tracker - Reset and Recreate Schema
-- This will DROP existing tables and recreate them

-- Drop existing tables (in correct order due to foreign keys)
DROP TABLE IF EXISTS attendance CASCADE;
DROP TABLE IF EXISTS interns CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Drop existing triggers and functions
DROP TRIGGER IF EXISTS update_interns_updated_at ON interns;
DROP TRIGGER IF EXISTS update_attendance_updated_at ON attendance;
DROP FUNCTION IF EXISTS update_updated_at_column();

-- 1. Create users table
CREATE TABLE users (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('head', 'buddy')),
    department TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Create interns table
CREATE TABLE interns (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    reg_no TEXT NOT NULL,
    supervisor TEXT NOT NULL,
    department TEXT NOT NULL,
    month TEXT NOT NULL,
    year INTEGER NOT NULL,
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Create attendance table
CREATE TABLE attendance (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    intern_id UUID REFERENCES interns(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('P', 'A', 'H', 'OD', 'Weekend')),
    marked_by UUID REFERENCES users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(intern_id, date)
);

-- 4. Insert default users (Heads)
INSERT INTO users (email, name, role, department) VALUES
    ('it.iaeste@karunya.edu.in', 'Jhanavi', 'head', 'IT-DA'),
    ('hr.iaeste@karunya.edu.in', 'Joshua', 'head', 'IR-HR'),
    ('iaeste@karunya.edu.in', 'Amal', 'head', 'President'),
    ('incoming.iaeste@karunya.edu.in', 'Soumya', 'head', 'Incoming'),
    ('outgoing.iaeste@karunya.edu.in', 'Akshitha', 'head', 'Outgoing'),
    ('admin.iaeste@karunya.edu.in', 'Madava', 'head', 'Admin'),
    ('pr.iaeste@karunya.edu.in', 'Antony', 'head', 'PR'),
    ('corporate.iaeste@karunya.edu.in', 'Vani', 'head', 'Corporate'),
    ('finance.iaeste@karunya.edu.in', 'Archana', 'head', 'Finance'),
    ('vivien231104.work@gmail.com', 'Vivien', 'head', 'Exchange');

-- 5. Insert default users (Buddies)
INSERT INTO users (email, name, role, department) VALUES
    ('aswinsamuel.work@gmail.com', 'Aswin', 'buddy', 'Buddy'),
    ('noelmathew.work@gmail.com', 'Noel', 'buddy', 'Buddy');

-- 6. Create indexes for better performance
CREATE INDEX idx_attendance_intern_id ON attendance(intern_id);
CREATE INDEX idx_attendance_date ON attendance(date);
CREATE INDEX idx_interns_month_year ON interns(month, year);

-- 7. Enable Row Level Security (RLS)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE interns ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;

-- 8. Create policies for access
CREATE POLICY "Allow read access to users" ON users FOR SELECT USING (true);
CREATE POLICY "Allow read access to interns" ON interns FOR SELECT USING (true);
CREATE POLICY "Allow read access to attendance" ON attendance FOR SELECT USING (true);

CREATE POLICY "Allow insert to interns" ON interns FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update to interns" ON interns FOR UPDATE USING (true);
CREATE POLICY "Allow delete to interns" ON interns FOR DELETE USING (true);

CREATE POLICY "Allow insert to attendance" ON attendance FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow update to attendance" ON attendance FOR UPDATE USING (true);
CREATE POLICY "Allow delete to attendance" ON attendance FOR DELETE USING (true);

-- 9. Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 10. Create triggers for updated_at
CREATE TRIGGER update_interns_updated_at BEFORE UPDATE ON interns
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_attendance_updated_at BEFORE UPDATE ON attendance
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 11. Enable realtime for tables
ALTER PUBLICATION supabase_realtime ADD TABLE interns;
ALTER PUBLICATION supabase_realtime ADD TABLE attendance;
