const http = require('http');
const fs = require('fs');
const path = require('path');

const sheltersPath = path.resolve(__dirname, 'authorized_shelters.json');
const shelters = JSON.parse(fs.readFileSync(sheltersPath, 'utf8'));

function buildDenseRoute(filterKey, orderKey) {
  const ordered = shelters
    .filter((s) => s[filterKey])
    .sort((a, b) => (a[orderKey] || 99) - (b[orderKey] || 99));

  const points = [];
  for (let i = 0; i < ordered.length - 1; i++) {
    const a = ordered[i];
    const b = ordered[i + 1];
    // At stop + 2 interpolated road points so Departed / Approaching / Upcoming transitions smoothly
    points.push({ lat: a.lat, lng: a.lng, name: a.name });
    points.push({ lat: a.lat + (b.lat - a.lat) * 0.35, lng: a.lng + (b.lng - a.lng) * 0.35, name: `Between ${a.name} & ${b.name}` });
    points.push({ lat: a.lat + (b.lat - a.lat) * 0.72, lng: a.lng + (b.lng - a.lng) * 0.72, name: `Approaching ${b.name}` });
  }
  const last = ordered[ordered.length - 1];
  points.push({ lat: last.lat, lng: last.lng, name: last.name });
  return points;
}

const line4Waypoints = buildDenseRoute('servesLine4', 'orderLine4');
const line4BWaypoints = buildDenseRoute('servesLine4B', 'orderLine4B');

let bus1Index = 4;
let bus2Index = 2;

console.log("====================================================================");
console.log(` Anbessa Corridor Simulator: Line 4 (${line4Waypoints.length} pts) & Line 4B (${line4BWaypoints.length} pts) `);
console.log("====================================================================");

setInterval(() => {
  const p1 = line4Waypoints[bus1Index];
  sendTelemetry("ANB-1042", p1.lat, p1.lng, 24.5);
  console.log(`[ANB-1042 Line 4 ] -> ${p1.name}`);
  bus1Index = (bus1Index + 1) % line4Waypoints.length;

  const p2 = line4BWaypoints[bus2Index];
  sendTelemetry("ANB-1088", p2.lat, p2.lng, 19.0);
  console.log(`[ANB-1088 Line 4B] -> ${p2.name}`);
  bus2Index = (bus2Index + 1) % line4BWaypoints.length;
}, 3000);

function sendTelemetry(busId, lat, lng, speed) {
  const payload = JSON.stringify({
    busId,
    lat,
    lng,
    speed: parseFloat((speed + (Math.random() * 4 - 2)).toFixed(1)),
    heading: 240.0,
    sentAt: Date.now()
  });

  const req = http.request({
    hostname: 'localhost',
    port: 5000,
    path: '/api/v1/telemetry',
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(payload) }
  });
  req.on('error', () => {});
  req.write(payload);
  req.end();
}