/** Découpage indicatif du Grand Lomé (cahier des charges v1.1, hypothèse 8). */

export interface LngLat {
  lng: number;
  lat: number;
}

export interface ZoneSeed {
  id: string;
  code: string;
  name: string;
  priority: number;
  hubName: string;
  hub: LngLat;
  neighborhoods: string[];
  /** Anneau fermé, ordre (longitude, latitude). */
  ring: LngLat[];
}

export interface UserSeed {
  id: string;
  phone: string;
  fullName: string;
  role: 'client' | 'courier' | 'zone_admin' | 'super_admin';
  /** Codes de zone d'attache (admin) ou zone d'attache livreur. */
  zoneCodes: string[];
  employmentType?: 'employee' | 'freelance';
  employeeNo?: string;
}

export const LOME_CITY_ID = '11111111-1111-4111-8111-111111111111';

export const LOME_ZONES: ZoneSeed[] = [
  {
    id: '22222222-2222-4222-8222-222222222201',
    code: 'LOM-CEN',
    name: 'Centre / Nyékonakpoè',
    priority: 1,
    hubName: 'Hub Centre — Grand Marché',
    hub: { lng: 1.212, lat: 6.132 },
    neighborhoods: [
      'Nyékonakpoè',
      'Kodjoviakopé',
      'Adawlato',
      'Assigamé',
      'Hanoukopé',
      'Kokétimé',
    ],
    ring: [
      { lng: 1.15, lat: 6.115 },
      { lng: 1.245, lat: 6.115 },
      { lng: 1.245, lat: 6.15 },
      { lng: 1.15, lat: 6.15 },
      { lng: 1.15, lat: 6.115 },
    ],
  },
  {
    id: '22222222-2222-4222-8222-222222222202',
    code: 'LOM-TOK',
    name: 'Tokoin / Hédzranawoé',
    priority: 2,
    hubName: 'Hub Tokoin Casablanca',
    hub: { lng: 1.21, lat: 6.172 },
    neighborhoods: ['Tokoin', 'Hédzranawoé', 'Nukafu', 'Doumassessé'],
    ring: [
      { lng: 1.18, lat: 6.15 },
      { lng: 1.245, lat: 6.15 },
      { lng: 1.245, lat: 6.195 },
      { lng: 1.18, lat: 6.195 },
      { lng: 1.18, lat: 6.15 },
    ],
  },
  {
    id: '22222222-2222-4222-8222-222222222203',
    code: 'LOM-BEZ',
    name: 'Bè / Baguida',
    priority: 3,
    hubName: 'Hub Bè Kpota',
    hub: { lng: 1.3, lat: 6.155 },
    neighborhoods: ['Bè', 'Akodésséwa', 'Kagomé', 'Baguida', 'Avépozo'],
    ring: [
      { lng: 1.245, lat: 6.115 },
      { lng: 1.39, lat: 6.115 },
      { lng: 1.39, lat: 6.195 },
      { lng: 1.245, lat: 6.195 },
      { lng: 1.245, lat: 6.115 },
    ],
  },
  {
    id: '22222222-2222-4222-8222-222222222204',
    code: 'LOM-AGO',
    name: 'Agoè',
    priority: 4,
    hubName: 'Hub Agoè-Nyivé',
    hub: { lng: 1.215, lat: 6.23 },
    neighborhoods: ['Agoè-Nyivé', 'Agoè-Assiyéyé', 'Cacavéli', 'Totsi', 'Agbalépédogan'],
    ring: [
      { lng: 1.18, lat: 6.195 },
      { lng: 1.27, lat: 6.195 },
      { lng: 1.27, lat: 6.27 },
      { lng: 1.18, lat: 6.27 },
      { lng: 1.18, lat: 6.195 },
    ],
  },
  {
    id: '22222222-2222-4222-8222-222222222205',
    code: 'LOM-ADI',
    name: 'Adidogomé',
    priority: 5,
    hubName: 'Hub Adidogomé',
    hub: { lng: 1.145, lat: 6.185 },
    neighborhoods: ['Adidogomé', 'Sagbado', 'Amadahomé', 'Djidjolé', 'Avédji'],
    ring: [
      { lng: 1.11, lat: 6.15 },
      { lng: 1.18, lat: 6.15 },
      { lng: 1.18, lat: 6.23 },
      { lng: 1.11, lat: 6.23 },
      { lng: 1.11, lat: 6.15 },
    ],
  },
];

export const SEED_USERS: UserSeed[] = [
  {
    id: '33333333-3333-4333-8333-333333333301',
    phone: '+22890000001',
    fullName: 'Ama Seka',
    role: 'super_admin',
    zoneCodes: [],
  },
  {
    id: '33333333-3333-4333-8333-333333333311',
    phone: '+22890000011',
    fullName: 'Koffi Agbeko',
    role: 'zone_admin',
    zoneCodes: ['LOM-CEN'],
  },
  {
    id: '33333333-3333-4333-8333-333333333312',
    phone: '+22890000012',
    fullName: 'Esi Lawson',
    role: 'zone_admin',
    zoneCodes: ['LOM-TOK'],
  },
  {
    id: '33333333-3333-4333-8333-333333333313',
    phone: '+22890000013',
    fullName: 'Yao Koffi',
    role: 'zone_admin',
    zoneCodes: ['LOM-BEZ'],
  },
  {
    id: '33333333-3333-4333-8333-333333333314',
    phone: '+22890000014',
    fullName: 'Akoua Dossou',
    role: 'zone_admin',
    zoneCodes: ['LOM-AGO'],
  },
  {
    id: '33333333-3333-4333-8333-333333333315',
    phone: '+22890000015',
    fullName: 'Komlan Akakpo',
    role: 'zone_admin',
    zoneCodes: ['LOM-ADI'],
  },
  {
    id: '33333333-3333-4333-8333-333333333321',
    phone: '+22890100001',
    fullName: 'Kodjo Afanou',
    role: 'courier',
    zoneCodes: ['LOM-TOK'],
    employmentType: 'employee',
    employeeNo: 'KB-LOM-048',
  },
  {
    id: '33333333-3333-4333-8333-333333333322',
    phone: '+22890100002',
    fullName: 'Afi Dosseh',
    role: 'courier',
    zoneCodes: ['LOM-CEN'],
    employmentType: 'freelance',
  },
  {
    id: '33333333-3333-4333-8333-333333333331',
    phone: '+22890200001',
    fullName: 'Mawuli Abalo',
    role: 'client',
    zoneCodes: [],
  },
];

export const SEED_MOTO = {
  id: '44444444-4444-4444-8444-444444444401',
  plate: 'TG 4521 AB',
  model: 'Yamaha Crypton',
  zoneCode: 'LOM-TOK',
  courierId: '33333333-3333-4333-8333-333333333321',
  odometerKm: 12450,
  assignmentId: '44444444-4444-4444-8444-444444444411',
};

export const DEV_OTP_CODE = '123456';

export function zoneByCode(code: string): ZoneSeed {
  const zone = LOME_ZONES.find((item) => item.code === code);
  if (!zone) {
    throw new Error(`Zone inconnue : ${code}`);
  }
  return zone;
}

export function ringToMultipolygonWkt(ring: LngLat[]): string {
  const coords = ring.map((point) => `${formatCoord(point.lng)} ${formatCoord(point.lat)}`).join(', ');
  return `SRID=4326;MULTIPOLYGON(((${coords})))`;
}

export function pointWkt(point: LngLat): string {
  return `SRID=4326;POINT(${formatCoord(point.lng)} ${formatCoord(point.lat)})`;
}

function formatCoord(value: number): string {
  return value.toFixed(3);
}
