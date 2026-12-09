CREATE TABLE IF NOT EXISTS admin_benefit_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  title text NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100),
  description text NOT NULL DEFAULT '' CHECK (length(description) <= 500),
  benefit_type text NOT NULL CHECK (benefit_type IN ('membership_extension', 'event_pass')),
  duration_days integer NOT NULL CHECK (duration_days BETWEEN 1 AND 365),
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS admin_benefit_templates_gym_active_idx
  ON admin_benefit_templates (gym_id, active, title);

ALTER TABLE client_courtesy_passes
  ADD COLUMN IF NOT EXISTS template_id uuid REFERENCES admin_benefit_templates(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS valid_for_days integer,
  ADD COLUMN IF NOT EXISTS valid_until date;

-- Existing event passes remain readable with their original event_date. New
-- event passes use a number of valid days and a computed expiry date instead.
ALTER TABLE client_courtesy_passes
  DROP CONSTRAINT IF EXISTS courtesy_pass_type_fields;

-- Earlier event passes allowed an empty event date. Give those legacy rows a
-- stable historical date before tightening the type constraint.
UPDATE client_courtesy_passes
SET event_date = created_at::date
WHERE benefit_type = 'event_pass'
  AND event_date IS NULL
  AND valid_for_days IS NULL;

ALTER TABLE client_courtesy_passes
  ADD CONSTRAINT courtesy_pass_type_fields CHECK (
    (benefit_type = 'membership_extension' AND extra_days BETWEEN 1 AND 365
      AND event_date IS NULL AND membership_ends_on_after IS NOT NULL
      AND status = 'applied' AND valid_for_days IS NULL AND valid_until IS NULL) OR
    (benefit_type = 'event_pass' AND extra_days = 0
      AND membership_ends_on_after IS NULL AND status = 'available'
      AND ((event_date IS NOT NULL AND valid_for_days IS NULL AND valid_until IS NULL)
        OR (event_date IS NULL AND valid_for_days BETWEEN 1 AND 365 AND valid_until IS NOT NULL)))
  );
