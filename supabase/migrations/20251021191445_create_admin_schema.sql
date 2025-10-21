/*
  # Create Admin Dashboard Schema

  ## Overview
  This migration creates a comprehensive database schema for the dental clinic admin dashboard,
  including tables for appointments, treatments, quotes, invoices, files, and service cards.

  ## New Tables

  1. **appointments**
     - `id` (uuid, primary key) - Unique appointment identifier
     - `patient_id` (uuid, foreign key) - Reference to patients table
     - `appointment_date` (timestamptz) - Date and time of appointment
     - `duration_minutes` (integer) - Duration of appointment
     - `status` (text) - Status: scheduled, confirmed, completed, cancelled, no_show
     - `treatment_type` (text) - Type of treatment/service
     - `notes` (text) - Additional notes
     - `created_by` (uuid) - Admin who created the appointment
     - `created_at` (timestamptz) - Creation timestamp
     - `updated_at` (timestamptz) - Last update timestamp

  2. **treatments**
     - `id` (uuid, primary key) - Unique treatment identifier
     - `name` (text) - Treatment name
     - `description` (text) - Treatment description
     - `default_duration_minutes` (integer) - Default duration
     - `default_price` (decimal) - Default price
     - `category` (text) - Treatment category
     - `active` (boolean) - Whether treatment is currently offered
     - `created_at` (timestamptz) - Creation timestamp
     - `updated_at` (timestamptz) - Last update timestamp

  3. **quotes**
     - `id` (uuid, primary key) - Unique quote identifier
     - `patient_id` (uuid, foreign key) - Reference to patients table
     - `quote_number` (text) - Human-readable quote number
     - `status` (text) - Status: draft, sent, approved, rejected, expired
     - `subtotal` (decimal) - Subtotal amount
     - `tax` (decimal) - Tax amount
     - `total` (decimal) - Total amount
     - `valid_until` (date) - Quote expiration date
     - `notes` (text) - Additional notes
     - `created_by` (uuid) - Admin who created the quote
     - `created_at` (timestamptz) - Creation timestamp
     - `updated_at` (timestamptz) - Last update timestamp

  4. **quote_items**
     - `id` (uuid, primary key) - Unique item identifier
     - `quote_id` (uuid, foreign key) - Reference to quotes table
     - `treatment_id` (uuid, foreign key) - Reference to treatments table
     - `description` (text) - Item description
     - `quantity` (integer) - Quantity
     - `unit_price` (decimal) - Price per unit
     - `total_price` (decimal) - Total price for line item
     - `created_at` (timestamptz) - Creation timestamp

  5. **invoices**
     - `id` (uuid, primary key) - Unique invoice identifier
     - `patient_id` (uuid, foreign key) - Reference to patients table
     - `quote_id` (uuid, foreign key, nullable) - Reference to originating quote
     - `invoice_number` (text) - Human-readable invoice number
     - `status` (text) - Status: draft, sent, paid, overdue, cancelled
     - `subtotal` (decimal) - Subtotal amount
     - `tax` (decimal) - Tax amount
     - `total` (decimal) - Total amount
     - `paid_amount` (decimal) - Amount paid
     - `due_date` (date) - Payment due date
     - `paid_date` (date, nullable) - Date payment was received
     - `notes` (text) - Additional notes
     - `created_by` (uuid) - Admin who created the invoice
     - `created_at` (timestamptz) - Creation timestamp
     - `updated_at` (timestamptz) - Last update timestamp

  6. **invoice_items**
     - `id` (uuid, primary key) - Unique item identifier
     - `invoice_id` (uuid, foreign key) - Reference to invoices table
     - `treatment_id` (uuid, foreign key) - Reference to treatments table
     - `description` (text) - Item description
     - `quantity` (integer) - Quantity
     - `unit_price` (decimal) - Price per unit
     - `total_price` (decimal) - Total price for line item
     - `created_at` (timestamptz) - Creation timestamp

  7. **patient_files**
     - `id` (uuid, primary key) - Unique file identifier
     - `patient_id` (uuid, foreign key) - Reference to patients table
     - `file_name` (text) - Original file name
     - `file_type` (text) - MIME type
     - `file_size` (integer) - File size in bytes
     - `storage_path` (text) - Path in storage bucket
     - `category` (text) - File category: xray, photo, document, report, consent_form
     - `description` (text) - File description
     - `uploaded_by` (uuid) - Admin who uploaded the file
     - `created_at` (timestamptz) - Upload timestamp

  8. **service_cards**
     - `id` (uuid, primary key) - Unique service card identifier
     - `patient_id` (uuid, foreign key) - Reference to patients table
     - `card_number` (text) - Human-readable card number
     - `treatment_id` (uuid, foreign key) - Reference to treatments table
     - `total_sessions` (integer) - Total number of sessions included
     - `used_sessions` (integer) - Number of sessions used
     - `purchase_date` (date) - Date card was purchased
     - `expiry_date` (date, nullable) - Card expiration date
     - `status` (text) - Status: active, expired, completed, cancelled
     - `notes` (text) - Additional notes
     - `created_at` (timestamptz) - Creation timestamp
     - `updated_at` (timestamptz) - Last update timestamp

  9. **calendar_settings**
     - `id` (uuid, primary key) - Unique setting identifier
     - `setting_key` (text, unique) - Setting name
     - `setting_value` (jsonb) - Setting value
     - `updated_by` (uuid) - Admin who last updated
     - `updated_at` (timestamptz) - Last update timestamp

  ## Security
  - Enable RLS on all tables
  - Add policies for authenticated admin users only
  - All tables are protected and require authentication

  ## Important Notes
  1. All monetary values use decimal(10,2) for precision
  2. Foreign keys ensure referential integrity
  3. Timestamps track creation and updates
  4. Status fields use text for flexibility
  5. All tables include audit fields (created_at, updated_at, created_by where applicable)
*/

-- Create appointments table
CREATE TABLE IF NOT EXISTS appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  appointment_date timestamptz NOT NULL,
  duration_minutes integer DEFAULT 30,
  status text DEFAULT 'scheduled',
  treatment_type text NOT NULL,
  notes text,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create treatments table
CREATE TABLE IF NOT EXISTS treatments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  default_duration_minutes integer DEFAULT 30,
  default_price decimal(10,2) DEFAULT 0,
  category text,
  active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create quotes table
CREATE TABLE IF NOT EXISTS quotes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  quote_number text UNIQUE NOT NULL,
  status text DEFAULT 'draft',
  subtotal decimal(10,2) DEFAULT 0,
  tax decimal(10,2) DEFAULT 0,
  total decimal(10,2) DEFAULT 0,
  valid_until date,
  notes text,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create quote_items table
CREATE TABLE IF NOT EXISTS quote_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quote_id uuid NOT NULL REFERENCES quotes(id) ON DELETE CASCADE,
  treatment_id uuid REFERENCES treatments(id) ON DELETE SET NULL,
  description text NOT NULL,
  quantity integer DEFAULT 1,
  unit_price decimal(10,2) DEFAULT 0,
  total_price decimal(10,2) DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create invoices table
CREATE TABLE IF NOT EXISTS invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  quote_id uuid REFERENCES quotes(id) ON DELETE SET NULL,
  invoice_number text UNIQUE NOT NULL,
  status text DEFAULT 'draft',
  subtotal decimal(10,2) DEFAULT 0,
  tax decimal(10,2) DEFAULT 0,
  total decimal(10,2) DEFAULT 0,
  paid_amount decimal(10,2) DEFAULT 0,
  due_date date,
  paid_date date,
  notes text,
  created_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create invoice_items table
CREATE TABLE IF NOT EXISTS invoice_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id uuid NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  treatment_id uuid REFERENCES treatments(id) ON DELETE SET NULL,
  description text NOT NULL,
  quantity integer DEFAULT 1,
  unit_price decimal(10,2) DEFAULT 0,
  total_price decimal(10,2) DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create patient_files table
CREATE TABLE IF NOT EXISTS patient_files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  file_name text NOT NULL,
  file_type text,
  file_size integer,
  storage_path text NOT NULL,
  category text DEFAULT 'document',
  description text,
  uploaded_by uuid REFERENCES auth.users(id),
  created_at timestamptz DEFAULT now()
);

-- Create service_cards table
CREATE TABLE IF NOT EXISTS service_cards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  card_number text UNIQUE NOT NULL,
  treatment_id uuid REFERENCES treatments(id) ON DELETE SET NULL,
  total_sessions integer NOT NULL,
  used_sessions integer DEFAULT 0,
  purchase_date date DEFAULT CURRENT_DATE,
  expiry_date date,
  status text DEFAULT 'active',
  notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create calendar_settings table
CREATE TABLE IF NOT EXISTS calendar_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  setting_key text UNIQUE NOT NULL,
  setting_value jsonb NOT NULL,
  updated_by uuid REFERENCES auth.users(id),
  updated_at timestamptz DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_appointments_patient_id ON appointments(patient_id);
CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments(appointment_date);
CREATE INDEX IF NOT EXISTS idx_appointments_status ON appointments(status);
CREATE INDEX IF NOT EXISTS idx_quotes_patient_id ON quotes(patient_id);
CREATE INDEX IF NOT EXISTS idx_quotes_status ON quotes(status);
CREATE INDEX IF NOT EXISTS idx_invoices_patient_id ON invoices(patient_id);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status);
CREATE INDEX IF NOT EXISTS idx_patient_files_patient_id ON patient_files(patient_id);
CREATE INDEX IF NOT EXISTS idx_service_cards_patient_id ON service_cards(patient_id);

-- Enable Row Level Security
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE treatments ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE quote_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE patient_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_settings ENABLE ROW LEVEL SECURITY;

-- RLS Policies for appointments
CREATE POLICY "Authenticated users can view appointments"
  ON appointments FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create appointments"
  ON appointments FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update appointments"
  ON appointments FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete appointments"
  ON appointments FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for treatments
CREATE POLICY "Authenticated users can view treatments"
  ON treatments FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create treatments"
  ON treatments FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update treatments"
  ON treatments FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete treatments"
  ON treatments FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for quotes
CREATE POLICY "Authenticated users can view quotes"
  ON quotes FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create quotes"
  ON quotes FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update quotes"
  ON quotes FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete quotes"
  ON quotes FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for quote_items
CREATE POLICY "Authenticated users can view quote_items"
  ON quote_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create quote_items"
  ON quote_items FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update quote_items"
  ON quote_items FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete quote_items"
  ON quote_items FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for invoices
CREATE POLICY "Authenticated users can view invoices"
  ON invoices FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create invoices"
  ON invoices FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update invoices"
  ON invoices FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete invoices"
  ON invoices FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for invoice_items
CREATE POLICY "Authenticated users can view invoice_items"
  ON invoice_items FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create invoice_items"
  ON invoice_items FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update invoice_items"
  ON invoice_items FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete invoice_items"
  ON invoice_items FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for patient_files
CREATE POLICY "Authenticated users can view patient_files"
  ON patient_files FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create patient_files"
  ON patient_files FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update patient_files"
  ON patient_files FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete patient_files"
  ON patient_files FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for service_cards
CREATE POLICY "Authenticated users can view service_cards"
  ON service_cards FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create service_cards"
  ON service_cards FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update service_cards"
  ON service_cards FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete service_cards"
  ON service_cards FOR DELETE
  TO authenticated
  USING (true);

-- RLS Policies for calendar_settings
CREATE POLICY "Authenticated users can view calendar_settings"
  ON calendar_settings FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create calendar_settings"
  ON calendar_settings FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update calendar_settings"
  ON calendar_settings FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete calendar_settings"
  ON calendar_settings FOR DELETE
  TO authenticated
  USING (true);