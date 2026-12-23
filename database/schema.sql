CREATE EXTENSION IF NOT EXISTS postgis;
CREATE TABLE IF NOT EXISTS app_user (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name TEXT NOT NULL CHECK(length(name) BETWEEN 2 AND 100),
 email TEXT NOT NULL UNIQUE, password_hash TEXT NOT NULL, role TEXT NOT NULL DEFAULT 'user' CHECK(role IN ('user','admin')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS app_session (
 id UUID PRIMARY KEY, user_id UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
 expires_at TIMESTAMPTZ NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS app_session_expiry_idx ON app_session(expires_at);
DO $$ BEGIN CREATE TYPE parking_kind AS ENUM ('street','garage'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE reservation_status AS ENUM ('reserved','paid','cancelled','expired'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE resident_status AS ENUM ('pending','approved','rejected'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE IF NOT EXISTS parking_location (
 id TEXT PRIMARY KEY, name TEXT NOT NULL, kind parking_kind NOT NULL,
 capacity INTEGER NOT NULL CHECK(capacity >= 0), available INTEGER NOT NULL CHECK(available BETWEEN 0 AND capacity),
 price_per_hour NUMERIC(10,2) NOT NULL CHECK(price_per_hour >= 0),
 position GEOGRAPHY(POINT,4326) NOT NULL, is_active BOOLEAN NOT NULL DEFAULT true,
 data_source TEXT NOT NULL DEFAULT 'operator' CHECK(data_source IN ('operator','directory','test')),
 availability_verified BOOLEAN NOT NULL DEFAULT false, source_url TEXT,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER TABLE parking_location ADD COLUMN IF NOT EXISTS data_source TEXT NOT NULL DEFAULT 'operator';
ALTER TABLE parking_location ADD COLUMN IF NOT EXISTS availability_verified BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE parking_location ADD COLUMN IF NOT EXISTS source_url TEXT;
CREATE INDEX IF NOT EXISTS parking_location_position_gix ON parking_location USING GIST(position);
CREATE TABLE IF NOT EXISTS resident_application (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES app_user(id) ON DELETE CASCADE,
 address TEXT NOT NULL CHECK(length(address) BETWEEN 5 AND 500), status resident_status NOT NULL DEFAULT 'pending',
 submitted_at TIMESTAMPTZ NOT NULL DEFAULT now(), reviewed_at TIMESTAMPTZ,
 reviewed_by UUID REFERENCES app_user(id), evidence_mime TEXT, evidence_data BYTEA
);
ALTER TABLE resident_application ADD COLUMN IF NOT EXISTS evidence_mime TEXT;
ALTER TABLE resident_application ADD COLUMN IF NOT EXISTS evidence_data BYTEA;
CREATE UNIQUE INDEX IF NOT EXISTS one_pending_resident_request ON resident_application(user_id) WHERE status='pending';
CREATE TABLE IF NOT EXISTS parking_reservation (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID NOT NULL REFERENCES app_user(id),
 parking_location_id TEXT NOT NULL REFERENCES parking_location(id), starts_at TIMESTAMPTZ NOT NULL,
 ends_at TIMESTAMPTZ NOT NULL CHECK(ends_at>starts_at), amount NUMERIC(10,2) NOT NULL CHECK(amount>=0),
 status reservation_status NOT NULL DEFAULT 'reserved', payment_reference TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS reservation_user_idx ON parking_reservation(user_id,starts_at DESC);
-- Hide placeholder rows. Display availability only when supplied by an operator.
UPDATE parking_location SET is_active=false WHERE id IN ('street-1','street-2','garage-1','garage-2');
INSERT INTO parking_location(id,name,kind,capacity,available,price_per_hour,position,is_active,data_source,availability_verified,source_url) VALUES
 ('street-1','Rue des Ecoles','street',12,5,80,ST_SetSRID(ST_MakePoint(4.0459,36.7111),4326)::geography,true,'test',false,NULL),
 ('street-2','Boulevard principal','street',18,2,100,ST_SetSRID(ST_MakePoint(4.0470,36.7130),4326)::geography,true,'test',false,NULL),
 ('garage-1','Parking mairie','garage',40,14,120,ST_SetSRID(ST_MakePoint(4.0436,36.7099),4326)::geography,true,'test',false,NULL),
 ('garage-2','Parking du marché','garage',25,0,90,ST_SetSRID(ST_MakePoint(4.0418,36.7141),4326)::geography,true,'test',false,NULL),
 ('test-lot-central','Test Lot · Central','street',24,18,80,ST_SetSRID(ST_MakePoint(4.0459,36.7111),4326)::geography,true,'test',false,NULL),
 ('test-lot-market','Test Lot · Market','street',16,7,100,ST_SetSRID(ST_MakePoint(4.0430,36.7090),4326)::geography,true,'test',false,NULL),
 ('test-garage-north','Test Garage · North','garage',80,51,120,ST_SetSRID(ST_MakePoint(4.0480,36.7150),4326)::geography,true,'test',false,NULL),
 ('test-garage-station','Test Garage · Station','garage',45,0,90,ST_SetSRID(ST_MakePoint(4.0380,36.7040),4326)::geography,true,'test',false,NULL),
 ('tizi-stiti-ali','Parking Boulevard Stiti Ali','street',30,18,100,ST_SetSRID(ST_MakePoint(4.03441,36.70681),4326)::geography,true,'test',false,'https://mapcarta.com/fr/N2924193198'),
 ('tizi-ameyoud','Parking Ameyoud','street',24,11,80,ST_SetSRID(ST_MakePoint(4.05226,36.70123),4326)::geography,true,'test',false,'https://mapcarta.com/fr/W439136018')
ON CONFLICT(id) DO UPDATE SET name=EXCLUDED.name,position=EXCLUDED.position,is_active=true,
 data_source=EXCLUDED.data_source,availability_verified=false,source_url=EXCLUDED.source_url,
 capacity=CASE WHEN parking_location.data_source='directory' THEN EXCLUDED.capacity ELSE parking_location.capacity END,
 available=CASE WHEN parking_location.data_source='directory' THEN EXCLUDED.available ELSE least(parking_location.available,parking_location.capacity) END,
 price_per_hour=CASE WHEN parking_location.data_source='directory' THEN EXCLUDED.price_per_hour ELSE parking_location.price_per_hour END;
