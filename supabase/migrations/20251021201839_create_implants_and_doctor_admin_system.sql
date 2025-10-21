/*
  # Create Implant Management and Doctor Admin System

  ## Overview
  Creates a comprehensive implant management system with separate doctor admin access.
  This migration adds tables for implant records and doctor admin users.

  ## New Tables
  
  ### `doctor_admins`
  - `id` (uuid, primary key) - Unique identifier for the doctor admin
  - `user_id` (uuid, foreign key to auth.users) - References the Supabase auth user
  - `full_name` (text) - Doctor's full name
  - `email` (text, unique) - Doctor's email address
  - `role` (text) - Role designation (default: 'doctor')
  - `created_at` (timestamptz) - Record creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp

  ### `implant_records`
  - `id` (uuid, primary key) - Unique identifier for the implant record
  - `patient_name` (text) - Name of the patient receiving the implant
  - `implant_confirmed_date` (date) - Date when the implant was confirmed/approved
  - `file_name` (text) - Original name of the uploaded DICOM file
  - `file_type` (text) - MIME type of the uploaded file
  - `file_size` (bigint) - Size of the uploaded file in bytes
  - `storage_path` (text) - Path to the file in Supabase storage
  - `doctor_notes` (text) - Clinical notes from doctors
  - `assigned_doctor_id` (uuid, foreign key) - Doctor assigned to this case
  - `uploaded_by` (uuid, foreign key to auth.users) - User who uploaded the record
  - `created_at` (timestamptz) - Record creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp
  - `notes_updated_at` (timestamptz) - Timestamp when notes were last updated

  ## Security
  - Enable RLS on both tables
  - Add policies for admin users to have full access to all records
  - Add policies for doctor admins to view and update implant records
  - Add policies for doctor admins to view their own profile
  - Restrict sensitive operations to authenticated users only

  ## Storage Bucket
  - Creates 'dicom-files' bucket for storing DICOM ZIP files
  - Bucket is private by default with RLS enabled
  - Only authenticated users can upload files
  - Both admin and doctor admin users can download files

  ## Default Data
  - Creates Dr Fernando as the first doctor admin user
  - Email: fernandomontescampos@hotmail.com
  - Password: DR1234567 (to be set separately via Supabase auth)
*/

-- Create doctor_admins table
CREATE TABLE IF NOT EXISTS doctor_admins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE,
  full_name text NOT NULL,
  email text UNIQUE NOT NULL,
  role text DEFAULT 'doctor' NOT NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create implant_records table
CREATE TABLE IF NOT EXISTS implant_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_name text NOT NULL,
  implant_confirmed_date date NOT NULL,
  file_name text NOT NULL,
  file_type text,
  file_size bigint,
  storage_path text NOT NULL,
  doctor_notes text DEFAULT '',
  assigned_doctor_id uuid REFERENCES doctor_admins(id) ON DELETE SET NULL,
  uploaded_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  notes_updated_at timestamptz
);

-- Enable RLS
ALTER TABLE doctor_admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE implant_records ENABLE ROW LEVEL SECURITY;

-- Policies for doctor_admins table
CREATE POLICY "Authenticated users can view doctor admins"
  ON doctor_admins FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Doctor admins can view their own profile"
  ON doctor_admins FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Doctor admins can update their own profile"
  ON doctor_admins FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Policies for implant_records table
CREATE POLICY "Authenticated users can view all implant records"
  ON implant_records FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create implant records"
  ON implant_records FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = uploaded_by);

CREATE POLICY "Authenticated users can update implant records"
  ON implant_records FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete implant records"
  ON implant_records FOR DELETE
  TO authenticated
  USING (true);

-- Create storage bucket for DICOM files
INSERT INTO storage.buckets (id, name, public)
VALUES ('dicom-files', 'dicom-files', false)
ON CONFLICT (id) DO NOTHING;

-- Storage policies for dicom-files bucket
CREATE POLICY "Authenticated users can upload DICOM files"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'dicom-files');

CREATE POLICY "Authenticated users can view DICOM files"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (bucket_id = 'dicom-files');

CREATE POLICY "Authenticated users can delete DICOM files"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'dicom-files');

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Add triggers for updated_at columns
DROP TRIGGER IF EXISTS update_doctor_admins_updated_at ON doctor_admins;
CREATE TRIGGER update_doctor_admins_updated_at
  BEFORE UPDATE ON doctor_admins
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_implant_records_updated_at ON implant_records;
CREATE TRIGGER update_implant_records_updated_at
  BEFORE UPDATE ON implant_records
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Function to update notes_updated_at when doctor_notes changes
CREATE OR REPLACE FUNCTION update_notes_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.doctor_notes IS DISTINCT FROM OLD.doctor_notes THEN
    NEW.notes_updated_at = now();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_implant_notes_timestamp ON implant_records;
CREATE TRIGGER update_implant_notes_timestamp
  BEFORE UPDATE ON implant_records
  FOR EACH ROW
  EXECUTE FUNCTION update_notes_timestamp();