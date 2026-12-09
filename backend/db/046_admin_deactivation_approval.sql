CREATE TABLE IF NOT EXISTS admin_deactivation_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  requested_by uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  required_approvals smallint NOT NULL CHECK (required_approvals > 0),
  status request_status NOT NULL DEFAULT 'pending',
  requested_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz,
  resolved_by uuid REFERENCES users(id) ON DELETE SET NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS admin_deactivation_one_pending_per_user
  ON admin_deactivation_requests (requested_by)
  WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS admin_deactivation_pending_gym_idx
  ON admin_deactivation_requests (gym_id, requested_at)
  WHERE status = 'pending';

CREATE TABLE IF NOT EXISTS admin_deactivation_approvals (
  request_id uuid NOT NULL REFERENCES admin_deactivation_requests(id) ON DELETE CASCADE,
  admin_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  decision text NOT NULL CHECK (decision IN ('approved', 'rejected')),
  decided_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (request_id, admin_id)
);
