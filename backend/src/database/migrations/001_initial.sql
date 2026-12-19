-- Kaba Express — schéma initial (v1.1)
-- Fidèle au MCD PostgreSQL + PostGIS (08_mcd_erd.puml).
-- Les zones sont des MultiPolygon geography SRID 4326, indexées en GiST.
-- La vue `motorbikes` expose les motos de la flotte (vehicles.type = 'moto').

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

CREATE TYPE user_role AS ENUM ('client', 'courier', 'zone_admin', 'super_admin');
CREATE TYPE account_status AS ENUM ('pending', 'active', 'suspended', 'closed');
CREATE TYPE billing_mode AS ENUM ('monthly', 'prepaid');
CREATE TYPE company_member_role AS ENUM ('admin', 'requester');
CREATE TYPE employment_type AS ENUM ('employee', 'freelance');
CREATE TYPE kyc_status AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE courier_availability AS ENUM ('off_duty', 'available', 'on_mission', 'pause');
CREATE TYPE zone_status AS ENUM ('active', 'inactive');
CREATE TYPE after_dropoff_mode AS ENUM ('return_home', 'take_in_dropoff_zone');
CREATE TYPE policy_audience AS ENUM ('employee', 'freelance', 'all');
CREATE TYPE loan_status AS ENUM ('requested', 'accepted', 'refused', 'ended');
CREATE TYPE vehicle_type AS ENUM ('moto', 'car');
CREATE TYPE vehicle_owner AS ENUM ('company', 'courier');
CREATE TYPE vehicle_status AS ENUM ('active', 'maintenance', 'out_of_service');
CREATE TYPE maintenance_type AS ENUM ('oil_change', 'repair', 'inspection');
CREATE TYPE service_type AS ENUM ('parcel', 'shopping', 'express', 'b2b');
CREATE TYPE order_status AS ENUM (
  'draft',
  'awaiting_payment',
  'scheduled',
  'created',
  'assigned',
  'picking_up',
  'picked_up',
  'delivering',
  'delivered',
  'delivery_failed',
  'returned',
  'cancelled',
  'refunded',
  'closed'
);
CREATE TYPE parcel_size AS ENUM ('small', 'medium', 'large');
CREATE TYPE transport_mode AS ENUM ('moto', 'car');
CREATE TYPE stop_kind AS ENUM ('pickup', 'dropoff');
CREATE TYPE mission_status AS ENUM (
  'offered',
  'accepted',
  'refused',
  'in_progress',
  'completed',
  'cancelled'
);
CREATE TYPE assignment_mode AS ENUM ('auto', 'manual');
CREATE TYPE payment_kind AS ENUM ('order', 'tip', 'refund', 'payout');
CREATE TYPE payment_method AS ENUM ('tmoney', 'flooz', 'cash', 'b2b');
CREATE TYPE payment_status AS ENUM ('initiated', 'pending', 'succeeded', 'failed', 'refunded');
CREATE TYPE incident_type AS ENUM (
  'breakdown',
  'accident',
  'client_absent',
  'damaged_parcel',
  'other'
);
CREATE TYPE incident_status AS ENUM ('open', 'in_progress', 'resolved');
CREATE TYPE invoice_status AS ENUM ('issued', 'paid', 'overdue');
CREATE TYPE payroll_type AS ENUM ('fixed', 'bonus', 'commission', 'advance');

-- ---------------------------------------------------------------------------
-- Territoire
-- ---------------------------------------------------------------------------

CREATE TABLE cities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name varchar NOT NULL,
  country char(2) NOT NULL
);

CREATE TABLE zones (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  city_id uuid NOT NULL REFERENCES cities (id),
  parent_id uuid REFERENCES zones (id),
  code varchar NOT NULL UNIQUE,
  name varchar NOT NULL,
  area geography(MultiPolygon, 4326) NOT NULL,
  status zone_status NOT NULL DEFAULT 'active',
  hub_name varchar,
  hub_location geography(Point, 4326),
  valid_from date NOT NULL DEFAULT CURRENT_DATE,
  valid_to date,
  priority integer NOT NULL DEFAULT 100,
  neighborhoods text[] NOT NULL DEFAULT '{}',
  CONSTRAINT zones_validity_chk CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

CREATE INDEX zones_area_gix ON zones USING GIST (area);
CREATE INDEX zones_area_geom_gix ON zones USING GIST ((area::geometry));
CREATE INDEX zones_hub_gix ON zones USING GIST (hub_location);
CREATE INDEX zones_city_idx ON zones (city_id);

COMMENT ON COLUMN zones.area IS 'Polygone opérationnel SRID 4326. ST_Contains + index GiST (RG-15).';
COMMENT ON COLUMN zones.priority IS 'Ordre si un point tombe sur une frontière : la plus petite priorité l''emporte (RG-15).';

-- ---------------------------------------------------------------------------
-- Identité
-- ---------------------------------------------------------------------------

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  phone varchar(15) NOT NULL UNIQUE,
  full_name varchar,
  email varchar,
  role user_role NOT NULL,
  status account_status NOT NULL DEFAULT 'pending',
  locale varchar(5) NOT NULL DEFAULT 'fr',
  loyalty_points integer NOT NULL DEFAULT 0,
  referral_code varchar,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE zone_admins (
  zone_id uuid NOT NULL REFERENCES zones (id),
  user_id uuid NOT NULL REFERENCES users (id),
  is_primary boolean NOT NULL DEFAULT false,
  assigned_by uuid REFERENCES users (id),
  assigned_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (zone_id, user_id)
);

CREATE TABLE companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  legal_name varchar NOT NULL,
  nif varchar,
  rccm varchar,
  billing_mode billing_mode NOT NULL DEFAULT 'monthly',
  credit_limit_xof integer NOT NULL DEFAULT 0 CHECK (credit_limit_xof >= 0)
);

CREATE TABLE company_members (
  company_id uuid NOT NULL REFERENCES companies (id),
  user_id uuid NOT NULL REFERENCES users (id),
  member_role company_member_role NOT NULL DEFAULT 'requester',
  cost_center varchar,
  PRIMARY KEY (company_id, user_id)
);

CREATE TABLE couriers (
  user_id uuid PRIMARY KEY REFERENCES users (id),
  employment_type employment_type NOT NULL,
  employee_no varchar,
  contract_type varchar,
  grade integer,
  hired_on date,
  home_zone_id uuid REFERENCES zones (id),
  current_zone_id uuid REFERENCES zones (id),
  kyc_status kyc_status NOT NULL DEFAULT 'pending',
  base_salary_xof integer CHECK (base_salary_xof IS NULL OR base_salary_xof >= 0),
  commission_rate numeric(5, 2) CHECK (
    commission_rate IS NULL OR (commission_rate >= 0 AND commission_rate <= 100)
  ),
  availability courier_availability NOT NULL DEFAULT 'off_duty',
  current_pos geography(Point, 4326),
  rating_avg numeric(3, 2) CHECK (rating_avg IS NULL OR (rating_avg >= 0 AND rating_avg <= 5)),
  personal_vehicle boolean NOT NULL DEFAULT false
);

CREATE INDEX couriers_home_zone_idx ON couriers (home_zone_id);
CREATE INDEX couriers_pos_gix ON couriers USING GIST (current_pos);

-- ---------------------------------------------------------------------------
-- Inter-zones (RG-17, RG-18)
-- ---------------------------------------------------------------------------

CREATE TABLE inter_zone_policies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  from_zone_id uuid NOT NULL REFERENCES zones (id),
  to_zone_id uuid REFERENCES zones (id),
  after_dropoff_mode after_dropoff_mode NOT NULL,
  max_jobs_outside smallint CHECK (max_jobs_outside IS NULL OR max_jobs_outside >= 0),
  max_minutes_outside smallint CHECK (max_minutes_outside IS NULL OR max_minutes_outside >= 0),
  applies_to policy_audience NOT NULL
);

CREATE UNIQUE INDEX inter_zone_policies_pair_uidx
  ON inter_zone_policies (
    from_zone_id,
    COALESCE(to_zone_id, '00000000-0000-0000-0000-000000000000'::uuid),
    applies_to
  );

CREATE TABLE courier_loans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  from_zone_id uuid NOT NULL REFERENCES zones (id),
  to_zone_id uuid NOT NULL REFERENCES zones (id),
  start_at timestamptz NOT NULL,
  end_at timestamptz NOT NULL,
  status loan_status NOT NULL DEFAULT 'requested',
  CONSTRAINT courier_loans_period_chk CHECK (end_at > start_at)
);

-- ---------------------------------------------------------------------------
-- Flotte
-- ---------------------------------------------------------------------------

CREATE TABLE vehicles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  plate varchar NOT NULL UNIQUE,
  type vehicle_type NOT NULL,
  model varchar,
  owner vehicle_owner NOT NULL,
  odometer_km integer NOT NULL DEFAULT 0 CHECK (odometer_km >= 0),
  status vehicle_status NOT NULL DEFAULT 'active',
  zone_id uuid REFERENCES zones (id),
  tracker_id varchar
);

CREATE VIEW motorbikes AS
  SELECT * FROM vehicles WHERE type = 'moto';

CREATE TABLE vehicle_assignments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vehicle_id uuid NOT NULL REFERENCES vehicles (id),
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  start_at timestamptz NOT NULL DEFAULT now(),
  end_at timestamptz,
  km_start integer CHECK (km_start IS NULL OR km_start >= 0),
  km_end integer CHECK (km_end IS NULL OR km_end >= 0)
);

CREATE TABLE maintenance_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vehicle_id uuid NOT NULL REFERENCES vehicles (id),
  type maintenance_type NOT NULL,
  cost_xof integer NOT NULL DEFAULT 0 CHECK (cost_xof >= 0),
  done_at date NOT NULL,
  garage varchar
);

CREATE TABLE shifts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  vehicle_id uuid REFERENCES vehicles (id),
  start_at timestamptz NOT NULL,
  end_at timestamptz
);

-- ---------------------------------------------------------------------------
-- Courses
-- ---------------------------------------------------------------------------

CREATE TABLE promo_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code varchar NOT NULL UNIQUE,
  value_xof integer NOT NULL CHECK (value_xof >= 0),
  valid_until date
);

CREATE TABLE orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  reference varchar NOT NULL UNIQUE,
  client_id uuid REFERENCES users (id),
  company_id uuid REFERENCES companies (id),
  service_type service_type NOT NULL,
  status order_status NOT NULL DEFAULT 'draft',
  parcel_size parcel_size,
  transport_mode transport_mode,
  quoted_price_xof integer CHECK (quoted_price_xof IS NULL OR quoted_price_xof >= 0),
  final_price_xof integer CHECK (final_price_xof IS NULL OR final_price_xof >= 0),
  delivery_pin_hash varchar,
  promo_code_id uuid REFERENCES promo_codes (id),
  pickup_zone_id uuid REFERENCES zones (id),
  dropoff_zone_id uuid REFERENCES zones (id),
  scheduled_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX orders_pickup_zone_idx ON orders (pickup_zone_id);
CREATE INDEX orders_status_idx ON orders (status);

CREATE TABLE order_stops (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
  seq smallint NOT NULL,
  kind stop_kind NOT NULL,
  address text NOT NULL,
  landmark text,
  location geography(Point, 4326),
  contact_name varchar,
  contact_phone varchar,
  done_at timestamptz,
  UNIQUE (order_id, seq)
);

CREATE INDEX order_stops_location_gix ON order_stops USING GIST (location);

CREATE TABLE missions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders (id),
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  status mission_status NOT NULL DEFAULT 'offered',
  assignment_mode assignment_mode NOT NULL DEFAULT 'auto',
  zone_id uuid REFERENCES zones (id),
  offered_at timestamptz NOT NULL DEFAULT now(),
  accepted_at timestamptz,
  payout_xof integer CHECK (payout_xof IS NULL OR payout_xof >= 0)
);

CREATE TABLE order_events (
  id bigserial PRIMARY KEY,
  order_id uuid NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
  status order_status NOT NULL,
  actor_id uuid,
  location geography(Point, 4326),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX order_events_location_gix ON order_events USING GIST (location);

-- Historique GPS partitionné par jour (la clé inclut recorded_at, exigence PostgreSQL).
CREATE TABLE gps_positions (
  id bigserial NOT NULL,
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  shift_id uuid REFERENCES shifts (id),
  mission_id uuid REFERENCES missions (id),
  location geography(Point, 4326) NOT NULL,
  speed real,
  heading real,
  accuracy real,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, recorded_at)
) PARTITION BY RANGE (recorded_at);

CREATE TABLE gps_positions_default PARTITION OF gps_positions DEFAULT;

CREATE INDEX gps_positions_courier_idx ON gps_positions (courier_id, recorded_at DESC);
CREATE INDEX gps_positions_location_gix ON gps_positions USING GIST (location);

CREATE TABLE delivery_proofs (
  order_id uuid PRIMARY KEY REFERENCES orders (id),
  photo_url text,
  signature_url text,
  pin_ok boolean NOT NULL DEFAULT false,
  location geography(Point, 4326),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid REFERENCES orders (id),
  kind payment_kind NOT NULL,
  method payment_method NOT NULL,
  amount_xof integer NOT NULL CHECK (amount_xof >= 0),
  status payment_status NOT NULL DEFAULT 'initiated',
  provider_ref varchar,
  idempotency_key varchar NOT NULL UNIQUE
);

CREATE TABLE ratings (
  order_id uuid PRIMARY KEY REFERENCES orders (id),
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  score smallint NOT NULL CHECK (score BETWEEN 1 AND 5),
  criteria text[] NOT NULL DEFAULT '{}',
  comment text
);

CREATE TABLE incidents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid REFERENCES orders (id),
  courier_id uuid REFERENCES couriers (user_id),
  vehicle_id uuid REFERENCES vehicles (id),
  type incident_type NOT NULL,
  status incident_status NOT NULL DEFAULT 'open',
  description text
);

-- ---------------------------------------------------------------------------
-- Finance
-- ---------------------------------------------------------------------------

CREATE TABLE pricing_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  zone_id uuid NOT NULL REFERENCES zones (id),
  base_xof integer NOT NULL CHECK (base_xof >= 0),
  per_km_xof integer NOT NULL CHECK (per_km_xof >= 0),
  size_supplements jsonb NOT NULL DEFAULT '{}',
  surcharges jsonb NOT NULL DEFAULT '{}'
);

CREATE TABLE invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES companies (id),
  period varchar NOT NULL,
  total_xof integer NOT NULL CHECK (total_xof >= 0),
  status invoice_status NOT NULL DEFAULT 'issued'
);

CREATE TABLE payroll_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  courier_id uuid NOT NULL REFERENCES couriers (user_id),
  period varchar NOT NULL,
  type payroll_type NOT NULL,
  amount_xof integer NOT NULL
);

-- ---------------------------------------------------------------------------
-- Détection de zone (RG-15) : ST_Contains, priorité, zones actives.
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION zone_containing(lat double precision, lng double precision)
RETURNS uuid
LANGUAGE sql
STABLE
AS $$
  SELECT z.id
  FROM zones z
  WHERE z.status = 'active'
    AND z.valid_from <= CURRENT_DATE
    AND (z.valid_to IS NULL OR z.valid_to >= CURRENT_DATE)
    AND ST_Contains(
      z.area::geometry,
      ST_SetSRID(ST_MakePoint(lng, lat), 4326)
    )
  ORDER BY z.priority ASC, z.code ASC
  LIMIT 1;
$$;
