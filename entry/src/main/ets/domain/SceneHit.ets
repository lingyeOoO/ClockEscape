import { Spot } from './Catalog';

// Measure edges in vp so a small allowance feels the same on different screen sizes.
function edgeDistance(x: number, y: number, ax: number, ay: number, bx: number, by: number): number {
  const dx = bx - ax;
  const dy = by - ay;
  const lengthSquared = dx * dx + dy * dy;
  const t = lengthSquared === 0 ? 0 : Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / lengthSquared));
  return Math.hypot(x - ax - t * dx, y - ay - t * dy);
}

export function sceneHit(objects: Spot[], x: number, y: number, width: number, height: number, reach: number): Spot | undefined {
  if (width <= 0 || height <= 0 || x < 0 || y < 0 || x > width || y > height) {
    return undefined;
  }
  const sx = width / 100;
  const sy = height / 100;
  let closest: Spot | undefined = undefined;
  let best = reach;
  for (const object of objects) {
    if (x < object.left * sx - reach || x > object.right * sx + reach ||
        y < object.top * sy - reach || y > object.bottom * sy + reach) {
      continue;
    }
    const outline = object.outline;
    let inside = false;
    let distance = Number.POSITIVE_INFINITY;
    for (let i = 0, j = outline.length - 2; i < outline.length; j = i, i += 2) {
      const ax = outline[j] * sx;
      const ay = outline[j + 1] * sy;
      const bx = outline[i] * sx;
      const by = outline[i + 1] * sy;
      if ((ay > y) !== (by > y) && x < ax + (y - ay) * (bx - ax) / (by - ay)) {
        inside = !inside;
      }
      distance = Math.min(distance, edgeDistance(x, y, ax, ay, bx, by));
    }
    if (inside || distance === 0) {
      return object;
    }
    if (distance <= best) {
      best = distance;
      closest = object;
    }
  }
  return closest;
}
