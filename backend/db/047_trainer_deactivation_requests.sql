CREATE TABLE IF NOT EXISTS trainer_deactivation_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  trainer_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status request_status NOT NULL DEFAULT 'pending',
  requested_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz,
  resolved_by uuid REFERENCES users(id) ON DELETE SET NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS trainer_deactivation_one_pending_per_user
  ON trainer_deactivation_requests (trainer_id)
  WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS trainer_deactivation_pending_gym_idx
  ON trainer_deactivation_requests (gym_id, requested_at)
  WHERE status = 'pending';
