import { randomUUID } from 'crypto';
import { Pool } from 'pg';
import { pointInRing } from './geo';
import { LOME_CITY_ID, LOME_ZONES, LngLat } from './lome-zones';

export interface ZoneRecord {
  id: string;
  code: string;
  name: string;
  status: 'active' | 'inactive';
  hubName: string;
  hubLat: number;
  hubLng: number;
  priority: number;
  cityId: string;
  polygon: LngLat[];
  neighborhoods: string[];
}

export interface NewZone {
  code: string;
  name: string;
  cityId?: string;
  hubName: string;
  hubLat: number;
  hubLng: number;
  priority?: number;
  polygon: LngLat[];
  neighborhoods?: string[];
  status?: 'active' | 'inactive';
}

export interface ZoneRepository {
  list(): Promise<ZoneRecord[]>;
  findById(id: string): Promise<ZoneRecord | null>;
  findContaining(lat: number, lng: number): Promise<ZoneRecord | null>;
  create(input: NewZone): Promise<ZoneRecord>;
  update(id: string, patch: Partial<NewZone>): Promise<ZoneRecord | null>;
}

export const ZONE_REPOSITORY = Symbol('ZONE_REPOSITORY');

export class InMemoryZoneRepository implements ZoneRepository {
  private readonly zones: ZoneRecord[];

  constructor(seed: ZoneRecord[] = seedZones()) {
    this.zones = seed.map((zone) => ({ ...zone, polygon: [...zone.polygon] }));
  }

  async list(): Promise<ZoneRecord[]> {
    return [...this.zones].sort(byPriority);
  }

  async findById(id: string): Promise<ZoneRecord | null> {
    return this.zones.find((zone) => zone.id === id) ?? null;
  }

  async findContaining(lat: number, lng: number): Promise<ZoneRecord | null> {
    const matches = this.zones
      .filter((zone) => zone.status === 'active' && pointInRing(lng, lat, zone.polygon))
      .sort(byPriority);
    return matches[0] ?? null;
  }

  async create(input: NewZone): Promise<ZoneRecord> {
    const created: ZoneRecord = {
      id: randomUUID(),
      code: input.code,
      name: input.name,
      status: input.status ?? 'active',
      hubName: input.hubName,
      hubLat: input.hubLat,
      hubLng: input.hubLng,
      priority: input.priority ?? 100,
      cityId: input.cityId ?? LOME_CITY_ID,
      polygon: closeRing(input.polygon),
      neighborhoods: input.neighborhoods ?? [],
    };
    this.zones.push(created);
    return created;
  }

  async update(id: string, patch: Partial<NewZone>): Promise<ZoneRecord | null> {
    const zone = this.zones.find((item) => item.id === id);
    if (!zone) {
      return null;
    }
    if (patch.code != null) zone.code = patch.code;
    if (patch.name != null) zone.name = patch.name;
    if (patch.hubName != null) zone.hubName = patch.hubName;
    if (patch.hubLat != null) zone.hubLat = patch.hubLat;
    if (patch.hubLng != null) zone.hubLng = patch.hubLng;
    if (patch.priority != null) zone.priority = patch.priority;
    if (patch.status != null) zone.status = patch.status;
    if (patch.neighborhoods != null) zone.neighborhoods = patch.neighborhoods;
    if (patch.polygon != null) zone.polygon = closeRing(patch.polygon);
    return zone;
  }
}

export function seedZones(): ZoneRecord[] {
  return LOME_ZONES.map((zone) => ({
    id: zone.id,
    code: zone.code,
    name: zone.name,
    status: 'active' as const,
    hubName: zone.hubName,
    hubLat: zone.hub.lat,
    hubLng: zone.hub.lng,
    priority: zone.priority,
    cityId: LOME_CITY_ID,
    polygon: zone.ring.map((point) => ({ ...point })),
    neighborhoods: [...zone.neighborhoods],
  }));
}

function byPriority(a: ZoneRecord, b: ZoneRecord): number {
  return a.priority - b.priority || a.code.localeCompare(b.code);
}

function closeRing(ring: LngLat[]): LngLat[] {
  if (ring.length === 0) {
    return ring;
  }
  const first = ring[0];
  const last = ring[ring.length - 1];
  if (!first || !last) {
    return ring;
  }
  if (first.lng === last.lng && first.lat === last.lat) {
    return ring.map((point) => ({ ...point }));
  }
  return [...ring.map((point) => ({ ...point })), { ...first }];
}

interface ZoneRow {
  id: string;
  code: string;
  name: string;
  status: 'active' | 'inactive';
  hub_name: string | null;
  hub_lat: number | null;
  hub_lng: number | null;
  priority: number;
  city_id: string;
  neighborhoods: string[] | null;
  geojson: string | null;
}

export class PgZoneRepository implements ZoneRepository {
  constructor(private readonly pool: Pool) {}

  async list(): Promise<ZoneRecord[]> {
    const result = await this.pool.query<ZoneRow>(`${selectSql()} ORDER BY priority ASC, code ASC`);
    return result.rows.map(mapRow);
  }

  async findById(id: string): Promise<ZoneRecord | null> {
    const result = await this.pool.query<ZoneRow>(`${selectSql()} WHERE id = $1`, [id]);
    const row = result.rows[0];
    return row ? mapRow(row) : null;
  }

  async findContaining(lat: number, lng: number): Promise<ZoneRecord | null> {
    const result = await this.pool.query<ZoneRow>(
      `${selectSql()}
       WHERE status = 'active'
         AND valid_from <= CURRENT_DATE
         AND (valid_to IS NULL OR valid_to >= CURRENT_DATE)
         AND ST_Contains(area::geometry, ST_SetSRID(ST_MakePoint($1, $2), 4326))
       ORDER BY priority ASC, code ASC
       LIMIT 1`,
      [lng, lat],
    );
    const row = result.rows[0];
    return row ? mapRow(row) : null;
  }

  async create(input: NewZone): Promise<ZoneRecord> {
    const id = randomUUID();
    const ring = closeRing(input.polygon);
    await this.pool.query(
      `INSERT INTO zones (
         id, city_id, code, name, area, status, hub_name, hub_location, valid_from, priority, neighborhoods
       ) VALUES (
         $1, $2, $3, $4,
         ST_GeogFromText($5),
         $6, $7,
         ST_GeogFromText($8),
         CURRENT_DATE, $9, $10
       )`,
      [
        id,
        input.cityId ?? LOME_CITY_ID,
        input.code,
        input.name,
        ringToWkt(ring),
        input.status ?? 'active',
        input.hubName,
        `SRID=4326;POINT(${input.hubLng} ${input.hubLat})`,
        input.priority ?? 100,
        input.neighborhoods ?? [],
      ],
    );
    const created = await this.findById(id);
    if (!created) {
      throw new Error('Zone créée introuvable');
    }
    return created;
  }

  async update(id: string, patch: Partial<NewZone>): Promise<ZoneRecord | null> {
    const current = await this.findById(id);
    if (!current) {
      return null;
    }
    const next = {
      ...current,
      ...patch,
      polygon: patch.polygon ? closeRing(patch.polygon) : current.polygon,
    };
    await this.pool.query(
      `UPDATE zones SET
         code = $2,
         name = $3,
         status = $4,
         hub_name = $5,
         hub_location = ST_GeogFromText($6),
         priority = $7,
         neighborhoods = $8,
         area = ST_GeogFromText($9)
       WHERE id = $1`,
      [
        id,
        next.code,
        next.name,
        next.status,
        next.hubName,
        `SRID=4326;POINT(${next.hubLng} ${next.hubLat})`,
        next.priority,
        next.neighborhoods,
        ringToWkt(next.polygon),
      ],
    );
    return this.findById(id);
  }
}

function selectSql(): string {
  return `SELECT id, code, name, status, hub_name,
            ST_Y(hub_location::geometry) AS hub_lat,
            ST_X(hub_location::geometry) AS hub_lng,
            priority, city_id, neighborhoods,
            ST_AsGeoJSON(area::geometry) AS geojson
          FROM zones`;
}

function mapRow(row: ZoneRow): ZoneRecord {
  return {
    id: row.id,
    code: row.code,
    name: row.name,
    status: row.status,
    hubName: row.hub_name ?? '',
    hubLat: row.hub_lat ?? 0,
    hubLng: row.hub_lng ?? 0,
    priority: row.priority,
    cityId: row.city_id,
    polygon: polygonFromGeoJson(row.geojson),
    neighborhoods: row.neighborhoods ?? [],
  };
}

function polygonFromGeoJson(geojson: string | null): LngLat[] {
  if (!geojson) {
    return [];
  }
  const parsed = JSON.parse(geojson) as { type: string; coordinates: number[][][][] };
  const ring = parsed.coordinates[0]?.[0] ?? [];
  return ring.map(([lng, lat]) => ({ lng: lng ?? 0, lat: lat ?? 0 }));
}

function ringToWkt(ring: LngLat[]): string {
  const coords = ring.map((point) => `${point.lng} ${point.lat}`).join(', ');
  return `SRID=4326;MULTIPOLYGON(((${coords})))`;
}
