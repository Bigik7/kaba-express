import { LngLat } from './lome-zones';

/** Ray casting. L'anneau peut être fermé (premier point = dernier). */
export function pointInRing(lng: number, lat: number, ring: LngLat[]): boolean {
  let inside = false;
  for (let i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    const current = ring[i];
    const previous = ring[j];
    if (!current || !previous) {
      continue;
    }
    const yi = current.lat;
    const yj = previous.lat;
    const xi = current.lng;
    const xj = previous.lng;
    const intersects = yi > lat !== yj > lat && lng < ((xj - xi) * (lat - yi)) / (yj - yi) + xi;
    if (intersects) {
      inside = !inside;
    }
  }
  return inside;
}
