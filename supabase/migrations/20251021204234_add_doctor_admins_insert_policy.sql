/*
  # Add INSERT policy for doctor_admins table

  ## Changes
  - Add policy to allow authenticated admin users to insert doctor admin records
  - This allows the admin to create new doctor admin accounts through the Doctor Management module

  ## Security
  - Only authenticated users can create doctor admin records
  - This assumes admin users are authenticated and have access to the admin dashboard
*/

-- Add INSERT policy for doctor_admins
CREATE POLICY "Authenticated users can create doctor admins"
  ON doctor_admins FOR INSERT
  TO authenticated
  WITH CHECK (true);