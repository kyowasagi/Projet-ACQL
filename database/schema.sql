CREATE EXTENSION IF NOT EXISTS postgis;
CREATE TYPE parking_kind AS ENUM ('street','garage');
CREATE TYPE reservation_status AS ENUM ('reserved','paid','cancelled','expired');
CREATE TYPE resident_status AS ENUM ('pending','approved','rejected');
CREATE TABLE parking_location (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, name TEXT NOT NULL,
  kind parking_kind NOT NULL, capacity INTEGER NOT NULL CHECK(capacity >= 0),
  available INTEGER NOT NULL CHECK(available BETWEEN 0 AND capacity),
  price_per_hour NUMERIC(10,2) NOT NULL CHECK(price_per_hour >= 0),
  position GEOGRAPHY(POINT,4326) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX parking_location_position_gix ON parking_location USING GIST(position);
CREATE TABLE resident_application (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, full_name TEXT NOT NULL,
  email TEXT NOT NULL, address TEXT NOT NULL, status resident_status NOT NULL DEFAULT 'pending',
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT now(), reviewed_at TIMESTAMPTZ
);
CREATE TABLE parking_reservation (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  parking_location_id BIGINT NOT NULL REFERENCES parking_location(id),
  resident_application_id BIGINT REFERENCES resident_application(id),
  starts_at TIMESTAMPTZ NOT NULL DEFAULT now(), ends_at TIMESTAMPTZ NOT NULL,
  amount NUMERIC(10,2) NOT NULL CHECK(amount >= 0), status reservation_status NOT NULL DEFAULT 'reserved',
  CHECK(ends_at > starts_at)
);
-- Production reservation creation must run in a transaction and conditionally decrement
-- available only when available > 0. Store payment-provider references, never PAN/CVV.
