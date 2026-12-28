const https = require('https');
const fs = require('fs');
const path = require('path');

const line4Waypoints = [
  [9.0197, 38.7989],
  [9.0175, 38.7905],
  [9.0155, 38.7820],
  [9.0130, 38.7710],
  [9.0105, 38.7578],
  [9.0108, 38.7444]
];

const line4BWaypoints = [
  [9.0197, 38.7989],
  [9.0180, 38.7860],
  [9.0160, 38.7780],
  [9.0142, 38.7700],
  [9.0115, 38.7610],
  [9.0105, 38.7578],
  [9.0108, 38.7444]
];

function pointToPolylineMeters(lat, lng, poly) {
  const cosLat = Math.cos((lat * Math.PI) / 180);
  const metersPerDegLat = 111320;
  let minM = Infinity;

  for (let i = 0; i < poly.length - 1; i++) {
    const [ay, ax0] = poly[i];
    const [by, bx0] = poly[i + 1];
    const ax = ax0 * cosLat, bx = bx0 * cosLat, px = lng * cosLat;
    const py = lat;
    const dx = bx - ax, dy = by - ay;
    const lenSq = dx * dx + dy * dy || 1e-12;
    const t = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / lenSq));
    const projX = ax + t * dx;
    const projY = ay + t * dy;
    const distDeg = Math.hypot(px - projX, py - projY);
    const distM = distDeg * metersPerDegLat;
    if (distM < minM) minM = distM;
  }
  return Math.round(minM);
}

function postOverpass(endpointUrl, query) {
  return new Promise((resolve, reject) => {
    const payload = 'data=' + encodeURIComponent(query);
    const req = https.request(
      endpointUrl,
      {
        method: 'POST',
        headers: {
          'User-Agent': 'addis-transit-aau-thesis/1.0 (student-research)',
          'Accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
          'Content-Length': Buffer.byteLength(payload)
        },
        timeout: 25000
      },
      (res) => {
        let body = '';
        res.on('data', (chunk) => (body += chunk));
        res.on('end', () => {
          if (res.statusCode !== 200) {
            return reject(new Error(`HTTP ${res.statusCode} from ${endpointUrl}: ${body.slice(0, 120)}`));
          }
          try {
            resolve(JSON.parse(body));
          } catch (err) {
            reject(new Error(`Invalid JSON from ${endpointUrl}: ${body.slice(0, 120)}`));
          }
        });
      }
    );
    req.on('timeout', () => { req.destroy(new Error(`Timeout on ${endpointUrl}`)); });
    req.on('error', reject);
    req.write(payload);
    req.end();
  });
}

(async () => {
  // Compact bounding box covering Megenagna <-> Mexico corridors
  const bbox = '9.007,38.741,9.024,38.803';
  const query = `
    [out:json][timeout:25];
    (
      node["highway"="bus_stop"](${bbox});
      node["public_transport"="platform"](${bbox});
      way["public_transport"="platform"](${bbox});
      node["amenity"="shelter"](${bbox});
    );
    out center tags;
  `;

  const mirrors = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter'
  ];

  let json = null;
  for (const url of mirrors) {
    try {
      console.log(`Querying ${url} ...`);
      json = await postOverpass(url, query);
      break;
    } catch (err) {
      console.warn(err.message);
    }
  }

  if (!json) {
    console.error('All Overpass mirrors failed. Try again shortly or check internet connectivity.');
    process.exit(1);
  }

  const allStops = (json.elements || [])
    .map((el) => {
      const lat = el.lat || el.center?.lat;
      const lng = el.lon || el.center?.lon;
      if (!lat || !lng) return null;
      const distLine4M = pointToPolylineMeters(lat, lng, line4Waypoints);
      const distLine4BM = pointToPolylineMeters(lat, lng, line4BWaypoints);
      return {
        osmId: el.id,
        name: el.tags?.['name:en'] || el.tags?.name || '(Unnamed OSM Stop)',
        nameAm: el.tags?.['name:am'] || null,
        lat,
        lng,
        hasShelter: el.tags?.shelter === 'yes' || el.tags?.amenity === 'shelter',
        operator: el.tags?.operator || 'unknown',
        distLine4M,
        distLine4BM
      };
    })
    .filter(Boolean);

  const line4 = allStops.filter((s) => s.distLine4M <= 120).sort((a, b) => b.lng - a.lng);
  const line4B = allStops.filter((s) => s.distLine4BM <= 120).sort((a, b) => b.lng - a.lng);

  const outPath = path.resolve(__dirname, 'osm_shelters_preview.json');
  fs.writeFileSync(
    outPath,
    JSON.stringify({ fetchedAt: new Date().toISOString(), totalInBox: allStops.length, line4, line4B }, null, 2),
    'utf8'
  );
  console.log(`Saved ${line4.length} Line 4 and ${line4B.length} Line 4B stops (from ${allStops.length} total in box) to ${outPath}`);
})();