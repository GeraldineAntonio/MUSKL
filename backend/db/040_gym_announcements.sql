CREATE TABLE IF NOT EXISTS gym_announcement_groups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  name text NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 80),
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (gym_id, name)
);

CREATE TABLE IF NOT EXISTS gym_announcement_group_members (
  group_id uuid NOT NULL REFERENCES gym_announcement_groups(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  PRIMARY KEY (group_id, user_id)
);

CREATE TABLE IF NOT EXISTS gym_announcements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  gym_id uuid NOT NULL REFERENCES gyms(id) ON DELETE CASCADE,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  title text NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100),
  body text NOT NULL CHECK (length(trim(body)) BETWEEN 1 AND 1200),
  audience text NOT NULL CHECK (audience IN ('all', 'clients', 'trainers', 'overdue_clients', 'selected', 'group')),
  starts_at timestamptz NOT NULL,
  expires_at timestamptz NOT NULL,
  group_id uuid REFERENCES gym_announcement_groups(id) ON DELETE SET NULL,
  push_enqueued_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (expires_at > starts_at)
);

CREATE TABLE IF NOT EXISTS gym_announcement_recipients (
  announcement_id uuid NOT NULL REFERENCES gym_announcements(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  PRIMARY KEY (announcement_id, user_id)
);

CREATE INDEX IF NOT EXISTS gym_announcements_active_idx
  ON gym_announcements (gym_id, starts_at, expires_at);
CREATE INDEX IF NOT EXISTS gym_announcement_recipients_user_idx
  ON gym_announcement_recipients (user_id, announcement_id);
