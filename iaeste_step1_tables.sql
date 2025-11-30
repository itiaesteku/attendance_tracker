-- STEP 1: Create Tables
-- Run this first

-- 1. Create users table
CREATE TABLE IF NOT EXISTS users (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('head', 'buddy')),
    department TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Create interns table
CREATE TABLE IF NOT EXISTS interns (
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
CREATE TABLE IF NOT EXISTS attendance (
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
    ('vivien231104.work@gmail.com', 'Vivien', 'head', 'Exchange'),
    ('aswinsamuel.work@gmail.com', 'Aswin', 'buddy', 'Buddy'),
    ('noelmathew.work@gmail.com', 'Noel', 'buddy', 'Buddy')
ON CONFLICT (email) DO NOTHING;

-- 5. Create indexes
CREATE INDEX IF NOT EXISTS idx_attendance_intern_id ON attendance(intern_id);
CREATE INDEX IF NOT EXISTS idx_attendance_date ON attendance(date);
CREATE INDEX IF NOT EXISTS idx_interns_month_year ON interns(month, year);
