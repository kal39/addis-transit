const http = require('http');

// Route 1: Line 4 Express Waypoints (via Haya Hulet & Bambis)
const line4Waypoints = [
  { lat: 9.0197, lng: 38.7989, name: "Megenagna Terminal" },
  { lat: 9.0175, lng: 38.7905, name: "Signal" },
  { lat: 9.0155, lng: 38.7820, name: "Haya Hulet" },
  { lat: 9.0130, lng: 38.7710, name: "Bambis" },
  { lat: 9.0105, lng: 38.7578, name: "Stadium" },
  { lat: 9.0108, lng: 38.7444, name: "Mexico Square Terminal" }
];

// Route 2: Line 4B Local Waypoints (via Urael & Kazanchis)
const line4BWaypoints = [
  { lat: 9.0197, lng: 38.7989, name: "Megenagna Terminal" },
  { lat: 9.0180, lng: 38.7860, name: "Hayahulet Bypass" },
  { lat: 9.0160, lng: 38.7780, name: "Urael Church" },
  { lat: 9.0142, lng: 38.7700, name: "Kazanchis" },
  { lat: 9.0115, lng: 38.7610, name: "Estifanos" },
  { lat: 9.0108, lng: 38.7444, name: "Mexico Square Terminal" }
];

let bus1Index = 3; // ANB-1042 starts near Bambis (Express)
let bus2Index = 1; // ANB-1088 starts near Urael (Local)

console.log("==============================================================");
console.log(" Anbessa Corridor Simulator: Megenagna ➔ Mexico Square        ");
console.log(" Simulating Line 4 (ANB-1042) and Line 4B (ANB-1088) live... ");
console.log("==============================================================");

setInterval(() => {
  // 1. Dispatch Line 4 (ANB-1042)
  const p1 = line4Waypoints[bus1Index];
  sendTelemetry("ANB-1042", p1.lat, p1.lng, 24.5);
  bus1Index = (bus1Index + 1) % line4Waypoints.length;

  // 2. Dispatch Line 4B (ANB-1088)
  const p2 = line4BWaypoints[bus2Index];
  sendTelemetry("ANB-1088", p2.lat, p2.lng, 19.0);
  bus2Index = (bus2Index + 1) % line4BWaypoints.length;

  console.log(`[DISPATCH] Line 4 at ${p1.name} | Line 4B at ${p2.name}`);
}, 3000);

function sendTelemetry(busId, lat, lng, speed) {
  const payload = JSON.stringify({
    busId: busId,
    lat: lat,
    lng: lng,
    speed: parseFloat((speed + (Math.random() * 4 - 2)).toFixed(1)),
    heading: 240.0,
    sentAt: Date.now()
  });

  const req = http.request({
    hostname: 'localhost',
    port: 5000,
    path: '/api/v1/telemetry',
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Content-Length': payload.length }
  });

  req.on('error', () => {});
  req.write(payload);
  req.end();
}
