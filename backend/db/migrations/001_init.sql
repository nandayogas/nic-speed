CREATE TABLE IF NOT EXISTS users (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email         TEXT NOT NULL UNIQUE,
  name          TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  role          TEXT NOT NULL DEFAULT 'VIEWER' CHECK (role IN ('ADMIN','ENGINEER','VIEWER')),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS controllers (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name             TEXT NOT NULL,
  manufacturer     TEXT,
  model            TEXT,
  processor_family TEXT,
  compatibility    TEXT NOT NULL DEFAULT 'NOT_TESTED'
                   CHECK (compatibility IN ('VERIFIED','PARTIAL','NOT_TESTED','UNSUPPORTED')),
  protocol_version TEXT,
  documentation    TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS devices (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ncp_device_id   TEXT UNIQUE,
  nickname        TEXT NOT NULL,
  connection_type TEXT NOT NULL CHECK (connection_type IN ('BLE','WIFI','USB','CAN','UART','SIMULATION')),
  authorized      BOOLEAN NOT NULL DEFAULT false,
  is_simulated    BOOLEAN NOT NULL DEFAULT true,
  controller_id   UUID REFERENCES controllers(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS firmware_records (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  version       TEXT NOT NULL,
  sha256        TEXT NOT NULL,
  controller_id UUID NOT NULL REFERENCES controllers(id) ON DELETE CASCADE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (controller_id, version)
);

CREATE TABLE IF NOT EXISTS config_profiles (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT NOT NULL,
  locked     BOOLEAN NOT NULL DEFAULT true,
  payload    JSONB NOT NULL DEFAULT '{}'::jsonb,
  device_id  UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS diagnostic_events (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  severity   TEXT NOT NULL CHECK (severity IN ('INFO','WARNING','ERROR')),
  code       TEXT NOT NULL,
  message    TEXT NOT NULL,
  device_id  UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  action     TEXT NOT NULL,
  detail     JSONB,
  user_id    UUID REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
