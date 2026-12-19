-- Seed de développement — 5 zones du Grand Lomé.
-- Généré par src/database/seed/render-seed.ts. Ne pas éditer à la main.
BEGIN;

INSERT INTO cities (id, name, country) VALUES ('11111111-1111-4111-8111-111111111111', 'Lomé', 'TG') ON CONFLICT (id) DO NOTHING;

INSERT INTO zones (
  id, city_id, code, name, area, status, hub_name, hub_location, valid_from, priority, neighborhoods
) VALUES
(
  '22222222-2222-4222-8222-222222222201',
  '11111111-1111-4111-8111-111111111111',
  'LOM-CEN',
  'Centre / Nyékonakpoè',
  ST_GeogFromText('SRID=4326;MULTIPOLYGON(((1.150 6.115, 1.245 6.115, 1.245 6.150, 1.150 6.150, 1.150 6.115)))'),
  'active',
  'Hub Centre — Grand Marché',
  ST_GeogFromText('SRID=4326;POINT(1.212 6.132)'),
  DATE '2026-01-01',
  1,
  ARRAY['Nyékonakpoè', 'Kodjoviakopé', 'Adawlato', 'Assigamé', 'Hanoukopé', 'Kokétimé']::text[]
),
(
  '22222222-2222-4222-8222-222222222202',
  '11111111-1111-4111-8111-111111111111',
  'LOM-TOK',
  'Tokoin / Hédzranawoé',
  ST_GeogFromText('SRID=4326;MULTIPOLYGON(((1.180 6.150, 1.245 6.150, 1.245 6.195, 1.180 6.195, 1.180 6.150)))'),
  'active',
  'Hub Tokoin Casablanca',
  ST_GeogFromText('SRID=4326;POINT(1.210 6.172)'),
  DATE '2026-01-01',
  2,
  ARRAY['Tokoin', 'Hédzranawoé', 'Nukafu', 'Doumassessé']::text[]
),
(
  '22222222-2222-4222-8222-222222222203',
  '11111111-1111-4111-8111-111111111111',
  'LOM-BEZ',
  'Bè / Baguida',
  ST_GeogFromText('SRID=4326;MULTIPOLYGON(((1.245 6.115, 1.390 6.115, 1.390 6.195, 1.245 6.195, 1.245 6.115)))'),
  'active',
  'Hub Bè Kpota',
  ST_GeogFromText('SRID=4326;POINT(1.300 6.155)'),
  DATE '2026-01-01',
  3,
  ARRAY['Bè', 'Akodésséwa', 'Kagomé', 'Baguida', 'Avépozo']::text[]
),
(
  '22222222-2222-4222-8222-222222222204',
  '11111111-1111-4111-8111-111111111111',
  'LOM-AGO',
  'Agoè',
  ST_GeogFromText('SRID=4326;MULTIPOLYGON(((1.180 6.195, 1.270 6.195, 1.270 6.270, 1.180 6.270, 1.180 6.195)))'),
  'active',
  'Hub Agoè-Nyivé',
  ST_GeogFromText('SRID=4326;POINT(1.215 6.230)'),
  DATE '2026-01-01',
  4,
  ARRAY['Agoè-Nyivé', 'Agoè-Assiyéyé', 'Cacavéli', 'Totsi', 'Agbalépédogan']::text[]
),
(
  '22222222-2222-4222-8222-222222222205',
  '11111111-1111-4111-8111-111111111111',
  'LOM-ADI',
  'Adidogomé',
  ST_GeogFromText('SRID=4326;MULTIPOLYGON(((1.110 6.150, 1.180 6.150, 1.180 6.230, 1.110 6.230, 1.110 6.150)))'),
  'active',
  'Hub Adidogomé',
  ST_GeogFromText('SRID=4326;POINT(1.145 6.185)'),
  DATE '2026-01-01',
  5,
  ARRAY['Adidogomé', 'Sagbado', 'Amadahomé', 'Djidjolé', 'Avédji']::text[]
)
ON CONFLICT (id) DO NOTHING;

INSERT INTO users (id, phone, full_name, role, status, locale) VALUES
('33333333-3333-4333-8333-333333333301', '+22890000001', 'Ama Seka', 'super_admin', 'active', 'fr'),
('33333333-3333-4333-8333-333333333311', '+22890000011', 'Koffi Agbeko', 'zone_admin', 'active', 'fr'),
('33333333-3333-4333-8333-333333333312', '+22890000012', 'Esi Lawson', 'zone_admin', 'active', 'fr'),
('33333333-3333-4333-8333-333333333313', '+22890000013', 'Yao Koffi', 'zone_admin', 'active', 'fr'),
('33333333-3333-4333-8333-333333333314', '+22890000014', 'Akoua Dossou', 'zone_admin', 'active', 'fr'),
('33333333-3333-4333-8333-333333333315', '+22890000015', 'Komlan Akakpo', 'zone_admin', 'active', 'fr'),
('33333333-3333-4333-8333-333333333321', '+22890100001', 'Kodjo Afanou', 'courier', 'active', 'fr'),
('33333333-3333-4333-8333-333333333322', '+22890100002', 'Afi Dosseh', 'courier', 'active', 'fr'),
('33333333-3333-4333-8333-333333333331', '+22890200001', 'Mawuli Abalo', 'client', 'active', 'fr')
ON CONFLICT (id) DO NOTHING;

INSERT INTO zone_admins (zone_id, user_id, is_primary, assigned_by, assigned_at) VALUES
('22222222-2222-4222-8222-222222222201', '33333333-3333-4333-8333-333333333311', true, '33333333-3333-4333-8333-333333333301', now()),
('22222222-2222-4222-8222-222222222202', '33333333-3333-4333-8333-333333333312', true, '33333333-3333-4333-8333-333333333301', now()),
('22222222-2222-4222-8222-222222222203', '33333333-3333-4333-8333-333333333313', true, '33333333-3333-4333-8333-333333333301', now()),
('22222222-2222-4222-8222-222222222204', '33333333-3333-4333-8333-333333333314', true, '33333333-3333-4333-8333-333333333301', now()),
('22222222-2222-4222-8222-222222222205', '33333333-3333-4333-8333-333333333315', true, '33333333-3333-4333-8333-333333333301', now())
ON CONFLICT (zone_id, user_id) DO NOTHING;

INSERT INTO couriers (
  user_id, employment_type, employee_no, contract_type, base_salary_xof, commission_rate,
  home_zone_id, current_zone_id, kyc_status, availability, rating_avg, personal_vehicle
) VALUES
('33333333-3333-4333-8333-333333333321', 'employee', 'KB-LOM-048', 'CDI', 85000, NULL, '22222222-2222-4222-8222-222222222202', '22222222-2222-4222-8222-222222222202', 'approved', 'off_duty', 4.80, false),
('33333333-3333-4333-8333-333333333322', 'freelance', NULL, NULL, NULL, 75.00, '22222222-2222-4222-8222-222222222201', '22222222-2222-4222-8222-222222222201', 'approved', 'off_duty', 4.80, true)
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO vehicles (
  id, plate, type, model, owner, odometer_km, status, zone_id
) VALUES (
  '44444444-4444-4444-8444-444444444401',
  'TG 4521 AB',
  'moto',
  'Yamaha Crypton',
  'company',
  12450,
  'active',
  '22222222-2222-4222-8222-222222222202'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO vehicle_assignments (
  id, vehicle_id, courier_id, start_at, km_start
) VALUES (
  '44444444-4444-4444-8444-444444444411',
  '44444444-4444-4444-8444-444444444401',
  '33333333-3333-4333-8333-333333333321',
  TIMESTAMPTZ '2026-12-01 07:00:00+00',
  12450
) ON CONFLICT (id) DO NOTHING;

INSERT INTO inter_zone_policies (
  id, from_zone_id, to_zone_id, after_dropoff_mode, max_jobs_outside, max_minutes_outside, applies_to
) VALUES
('55555555-5555-4555-8555-000000000001', '22222222-2222-4222-8222-222222222201', NULL, 'return_home', NULL, NULL, 'employee'),
('55555555-5555-4555-8555-000000000002', '22222222-2222-4222-8222-222222222201', NULL, 'take_in_dropoff_zone', 2, 45, 'freelance'),
('55555555-5555-4555-8555-000000000003', '22222222-2222-4222-8222-222222222202', NULL, 'return_home', NULL, NULL, 'employee'),
('55555555-5555-4555-8555-000000000004', '22222222-2222-4222-8222-222222222202', NULL, 'take_in_dropoff_zone', 2, 45, 'freelance'),
('55555555-5555-4555-8555-000000000005', '22222222-2222-4222-8222-222222222203', NULL, 'return_home', NULL, NULL, 'employee'),
('55555555-5555-4555-8555-000000000006', '22222222-2222-4222-8222-222222222203', NULL, 'take_in_dropoff_zone', 2, 45, 'freelance'),
('55555555-5555-4555-8555-000000000007', '22222222-2222-4222-8222-222222222204', NULL, 'return_home', NULL, NULL, 'employee'),
('55555555-5555-4555-8555-000000000008', '22222222-2222-4222-8222-222222222204', NULL, 'take_in_dropoff_zone', 2, 45, 'freelance'),
('55555555-5555-4555-8555-000000000009', '22222222-2222-4222-8222-222222222205', NULL, 'return_home', NULL, NULL, 'employee'),
('55555555-5555-4555-8555-000000000010', '22222222-2222-4222-8222-222222222205', NULL, 'take_in_dropoff_zone', 2, 45, 'freelance')
ON CONFLICT (id) DO NOTHING;

COMMIT;
