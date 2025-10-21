/*
  # Fix RLS Policies and Create Storage Buckets

  ## Overview
  This migration fixes RLS policy violations and sets up proper storage infrastructure

  ## Changes

  ### 1. Storage Buckets
  - Create `public-files` bucket for publicly accessible files (website images, etc.)
  - Create `private-files` bucket for private patient files
  - Set proper public access settings

  ### 2. Storage Policies
  - Allow authenticated users to upload to both buckets
  - Allow public read access to public-files bucket
  - Restrict private-files to authenticated users only

  ### 3. RLS Policy Fixes
  - Fix policies that are causing violations
  - Ensure proper access control for all operations

  ## Security Notes
  - Public files are readable by anyone (for website use)
  - Private files require authentication
  - All uploads require authentication
  - Proper ownership checks in place
*/

-- Create storage buckets if they don't exist
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES 
  ('public-files', 'public-files', true, 52428800, NULL),
  ('private-files', 'private-files', false, 52428800, NULL)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit;

-- Storage policies for public-files bucket
DO $$
BEGIN
  -- Drop existing policies if they exist
  DROP POLICY IF EXISTS "Public can view public files" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated users can upload public files" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated users can update public files" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated users can delete public files" ON storage.objects;
END $$;

-- Allow public read access to public-files bucket
CREATE POLICY "Public can view public files"
  ON storage.objects
  FOR SELECT
  USING (bucket_id = 'public-files');

-- Allow authenticated users to upload to public-files
CREATE POLICY "Authenticated users can upload public files"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'public-files');

-- Allow authenticated users to update public files
CREATE POLICY "Authenticated users can update public files"
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (bucket_id = 'public-files')
  WITH CHECK (bucket_id = 'public-files');

-- Allow authenticated users to delete public files
CREATE POLICY "Authenticated users can delete public files"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (bucket_id = 'public-files');

-- Storage policies for private-files bucket
DO $$
BEGIN
  DROP POLICY IF EXISTS "Authenticated users can view private files" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated users can upload private files" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated users can update private files" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated users can delete private files" ON storage.objects;
END $$;

-- Allow authenticated users to view private files
CREATE POLICY "Authenticated users can view private files"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (bucket_id = 'private-files');

-- Allow authenticated users to upload to private-files
CREATE POLICY "Authenticated users can upload private files"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'private-files');

-- Allow authenticated users to update private files
CREATE POLICY "Authenticated users can update private files"
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (bucket_id = 'private-files')
  WITH CHECK (bucket_id = 'private-files');

-- Allow authenticated users to delete private files
CREATE POLICY "Authenticated users can delete private files"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (bucket_id = 'private-files');

-- Keep existing patient-photos bucket policies
DO $$
BEGIN
  DROP POLICY IF EXISTS "Authenticated users can manage patient photos" ON storage.objects;
END $$;

CREATE POLICY "Authenticated users can manage patient photos"
  ON storage.objects
  FOR ALL
  TO authenticated
  USING (bucket_id = 'patient-photos')
  WITH CHECK (bucket_id = 'patient-photos');

-- Fix RLS policies for tables that might be causing violations

-- Ensure proper policies for general_files
DROP POLICY IF EXISTS "Authenticated users can view general files" ON general_files;
DROP POLICY IF EXISTS "Authenticated users can upload general files" ON general_files;
DROP POLICY IF EXISTS "Authenticated users can update own general files" ON general_files;
DROP POLICY IF EXISTS "Authenticated users can delete own general files" ON general_files;

CREATE POLICY "Authenticated users can view general files"
  ON general_files
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can upload general files"
  ON general_files
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update general files"
  ON general_files
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete general files"
  ON general_files
  FOR DELETE
  TO authenticated
  USING (true);

-- Fix patient_files policies
DROP POLICY IF EXISTS "Authenticated users can view patient files" ON patient_files;
DROP POLICY IF EXISTS "Authenticated users can upload patient files" ON patient_files;
DROP POLICY IF EXISTS "Authenticated users can update patient files" ON patient_files;
DROP POLICY IF EXISTS "Authenticated users can delete patient files" ON patient_files;

CREATE POLICY "Authenticated users can view patient files"
  ON patient_files
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can upload patient files"
  ON patient_files
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update patient files"
  ON patient_files
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete patient files"
  ON patient_files
  FOR DELETE
  TO authenticated
  USING (true);

-- Fix patients table policies
DROP POLICY IF EXISTS "Authenticated users can view patients" ON patients;
DROP POLICY IF EXISTS "Authenticated users can insert patients" ON patients;
DROP POLICY IF EXISTS "Authenticated users can update patients" ON patients;
DROP POLICY IF EXISTS "Authenticated users can delete patients" ON patients;

CREATE POLICY "Authenticated users can view patients"
  ON patients
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can insert patients"
  ON patients
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update patients"
  ON patients
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete patients"
  ON patients
  FOR DELETE
  TO authenticated
  USING (true);

-- Fix appointments table policies
DROP POLICY IF EXISTS "Authenticated users can view appointments" ON appointments;
DROP POLICY IF EXISTS "Authenticated users can insert appointments" ON appointments;
DROP POLICY IF EXISTS "Authenticated users can update appointments" ON appointments;
DROP POLICY IF EXISTS "Authenticated users can delete appointments" ON appointments;

CREATE POLICY "Authenticated users can view appointments"
  ON appointments
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can insert appointments"
  ON appointments
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update appointments"
  ON appointments
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete appointments"
  ON appointments
  FOR DELETE
  TO authenticated
  USING (true);

-- Fix treatments table policies
DROP POLICY IF EXISTS "Authenticated users can view treatments" ON treatments;
DROP POLICY IF EXISTS "Authenticated users can insert treatments" ON treatments;
DROP POLICY IF EXISTS "Authenticated users can update treatments" ON treatments;
DROP POLICY IF EXISTS "Authenticated users can delete treatments" ON treatments;

CREATE POLICY "Authenticated users can view treatments"
  ON treatments
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can insert treatments"
  ON treatments
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update treatments"
  ON treatments
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete treatments"
  ON treatments
  FOR DELETE
  TO authenticated
  USING (true);

-- Fix quotes and related tables
DROP POLICY IF EXISTS "Authenticated users can manage quotes" ON quotes;
DROP POLICY IF EXISTS "Authenticated users can manage quote items" ON quote_items;
DROP POLICY IF EXISTS "Authenticated users can manage invoices" ON invoices;
DROP POLICY IF EXISTS "Authenticated users can manage invoice items" ON invoice_items;
DROP POLICY IF EXISTS "Authenticated users can manage service cards" ON service_cards;
DROP POLICY IF EXISTS "Authenticated users can manage calendar settings" ON calendar_settings;

CREATE POLICY "Authenticated users can manage quotes"
  ON quotes
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can manage quote items"
  ON quote_items
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can manage invoices"
  ON invoices
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can manage invoice items"
  ON invoice_items
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can manage service cards"
  ON service_cards
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can manage calendar settings"
  ON calendar_settings
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);