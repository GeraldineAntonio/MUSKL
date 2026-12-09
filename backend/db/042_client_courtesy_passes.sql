CREATE TABLE IF NOT EXISTS client_courtesy_passes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  title text NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100),
  description text NOT NULL DEFAULT '' CHECK (length(description) <= 500),
  benefit_type text NOT NULL CHECK (benefit_type IN ('membership_extension', 'event_pass')),
  extra_days integer NOT NULL DEFAULT 0 CHECK (extra_days BETWEEN 0 AND 365),
  event_date date,
  membership_ends_on_after date,
  status text NOT NULL CHECK (status IN ('applied', 'available')),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT courtesy_pass_type_fields CHECK (
    (benefit_type = 'membership_extension' AND extra_days > 0 AND event_date IS NULL
      AND membership_ends_on_after IS NOT NULL AND status = 'applied') OR
    (benefit_type = 'event_pass' AND extra_days = 0
      AND membership_ends_on_after IS NULL AND status = 'available')
  )
);

CREATE INDEX IF NOT EXISTS client_courtesy_passes_gym_created_idx
  ON client_courtesy_passes (gym_id, created_at DESC);
CREATE INDEX IF NOT EXISTS client_courtesy_passes_client_created_idx
  ON client_courtesy_passes (client_id, created_at DESC);
