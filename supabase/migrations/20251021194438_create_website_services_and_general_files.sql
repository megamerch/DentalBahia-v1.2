/*
  # Create Website Service Cards and General Files Tables

  ## Overview
  This migration creates two new tables:
  1. `website_service_cards` - for managing public-facing service cards on the website
  2. `general_files` - for non-patient related files (clinic documents, forms, etc.)

  ## New Tables

  ### `website_service_cards`
  Stores the service cards displayed on the public website
  - `id` (uuid, primary key) - Unique identifier
  - `service_key` (text, unique) - Unique key for translation lookup (e.g., 'implants', 'braces')
  - `title` (text) - Service title override (optional, uses translation if null)
  - `description` (text) - Service description override (optional)
  - `image_url` (text) - Image URL for the service
  - `display_order` (integer) - Order to display services
  - `active` (boolean) - Whether the service is visible on the website
  - `created_at` (timestamptz) - Creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp

  ### `general_files`
  Stores general clinic files not related to specific patients
  - `id` (uuid, primary key) - Unique identifier
  - `file_name` (text) - Name of the file
  - `file_type` (text) - MIME type of the file
  - `file_size` (integer) - Size in bytes
  - `storage_path` (text) - Path in Supabase storage
  - `category` (text) - File category (forms, protocols, marketing, etc.)
  - `description` (text) - Optional file description
  - `uploaded_by` (uuid) - Reference to auth.users
  - `created_at` (timestamptz) - Upload timestamp

  ## Security
  - Enable RLS on both tables
  - Public can read active website_service_cards
  - Only authenticated users can manage these tables
  - Proper access control for file management

  ## Important Notes
  1. Website service cards use service_key to map to translation files
  2. General files are stored in a separate storage bucket
  3. All changes are safe and non-destructive
*/

-- Create website_service_cards table
CREATE TABLE IF NOT EXISTS website_service_cards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  service_key text UNIQUE NOT NULL,
  title text,
  description text,
  image_url text,
  display_order integer DEFAULT 0,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create general_files table
CREATE TABLE IF NOT EXISTS general_files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  file_name text NOT NULL,
  file_type text,
  file_size integer,
  storage_path text NOT NULL,
  category text DEFAULT 'document',
  description text,
  uploaded_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

-- Enable RLS
ALTER TABLE website_service_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE general_files ENABLE ROW LEVEL SECURITY;

-- RLS Policies for website_service_cards

-- Public can view active service cards
CREATE POLICY "Public can view active service cards"
  ON website_service_cards
  FOR SELECT
  USING (active = true);

-- Authenticated users can view all service cards
CREATE POLICY "Authenticated users can view all service cards"
  ON website_service_cards
  FOR SELECT
  TO authenticated
  USING (true);

-- Authenticated users can insert service cards
CREATE POLICY "Authenticated users can insert service cards"
  ON website_service_cards
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Authenticated users can update service cards
CREATE POLICY "Authenticated users can update service cards"
  ON website_service_cards
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- Authenticated users can delete service cards
CREATE POLICY "Authenticated users can delete service cards"
  ON website_service_cards
  FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for general_files

-- Authenticated users can view all general files
CREATE POLICY "Authenticated users can view general files"
  ON general_files
  FOR SELECT
  TO authenticated
  USING (true);

-- Authenticated users can upload general files
CREATE POLICY "Authenticated users can upload general files"
  ON general_files
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = uploaded_by);

-- Authenticated users can update their uploaded files
CREATE POLICY "Authenticated users can update own general files"
  ON general_files
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = uploaded_by)
  WITH CHECK (auth.uid() = uploaded_by);

-- Authenticated users can delete their uploaded files
CREATE POLICY "Authenticated users can delete own general files"
  ON general_files
  FOR DELETE
  TO authenticated
  USING (auth.uid() = uploaded_by);

-- Insert default service cards based on existing services
INSERT INTO website_service_cards (service_key, image_url, display_order, active)
VALUES
  ('implants', 'https://images.pexels.com/photos/6502305/pexels-photo-6502305.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1', 1, true),
  ('braces', 'https://clinicadental-bahia.com/wp-content/uploads/2018/02/Braces-569x485px-01-1170x614.png', 2, true),
  ('invisalign', 'https://images.pexels.com/photos/28407748/pexels-photo-28407748/free-photo-of-invisalign.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1', 3, true),
  ('aesthetic', 'https://images.pexels.com/photos/6627281/pexels-photo-6627281.jpeg', 4, true),
  ('restoration', 'https://clinicadental-bahia.com/wp-content/uploads/2018/02/dental_4-711x614.jpg', 5, true),
  ('cleaning', 'https://clinicadental-bahia.com/wp-content/uploads/2018/02/dental_2-711x614.jpg', 6, true),
  ('emergency', 'https://images.pexels.com/photos/14624608/pexels-photo-14624608.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1', 7, true)
ON CONFLICT (service_key) DO NOTHING;

-- Create updated_at trigger for website_service_cards
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger 
    WHERE tgname = 'update_website_service_cards_updated_at'
  ) THEN
    CREATE TRIGGER update_website_service_cards_updated_at
      BEFORE UPDATE ON website_service_cards
      FOR EACH ROW
      EXECUTE FUNCTION update_updated_at_column();
  END IF;
END $$;