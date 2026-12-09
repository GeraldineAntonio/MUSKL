CREATE TABLE IF NOT EXISTS membership_payment_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  membership_id uuid NOT NULL REFERENCES memberships(id) ON DELETE RESTRICT,
  plan_id uuid NOT NULL REFERENCES membership_plans(id) ON DELETE RESTRICT,
  recorded_by uuid REFERENCES users(id) ON DELETE SET NULL,
  amount_mxn numeric(10, 2) NOT NULL CHECK (amount_mxn >= 0),
  payment_method text NOT NULL DEFAULT 'manual',
  payment_status text NOT NULL DEFAULT 'paid' CHECK (payment_status = 'paid'),
  period_starts_on date NOT NULL,
  period_ends_on date NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  CHECK (period_ends_on >= period_starts_on)
);

CREATE INDEX IF NOT EXISTS membership_payment_records_gym_date_idx
  ON membership_payment_records (gym_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS membership_payment_records_client_date_idx
  ON membership_payment_records (client_id, recorded_at DESC);
