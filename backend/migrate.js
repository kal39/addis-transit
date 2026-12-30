require('dotenv').config();
const fs = require('fs');
const path = require('path');
const db = require('./db');

async function migrate() {
  console.log('[MIGRATION] Initializing PostgreSQL schema...');

  try {
    // 1. Enable PostGIS if installed on system
    let hasPostGIS = false;
    try {
      await db.query(`CREATE EXTENSION IF NOT EXISTS postgis;`);
      hasPostGIS = true;
      console.log('[POSTGIS] Spatial extension enabled!');
    } catch (e) {
      console.log('[POSTGIS NOTE] PostGIS bundle not yet installed via Stack Builder; using standard spatial lat/lng.');
    }

    // 2. Create Tables
    await db.query(`
      CREATE TABLE IF NOT EXISTS bus_stops (
        id VARCHAR(50) PRIMARY KEY,
        name VARCHAR(150) NOT NULL,
        name_am VARCHAR(150),
        name_om VARCHAR(150),
        lat DOUBLE PRECISION NOT NULL,
        lng DOUBLE PRECISION NOT NULL,
        stop_order INT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS fleet (
        bus_id VARCHAR(50) PRIMARY KEY,
        company VARCHAR(100) NOT NULL DEFAULT 'Anbessa City Bus',
        driver VARCHAR(150),
        line VARCHAR(100) NOT NULL,
        route_type VARCHAR(150),
        speed_kmh DOUBLE PRECISION DEFAULT 0.0,
        capacity VARCHAR(50),
        fare_etb NUMERIC(6,2) DEFAULT 5.00,
        next_stop VARCHAR(150),
        eta_minutes INT DEFAULT 0,
        status VARCHAR(100) DEFAULT 'On Time',
        lat DOUBLE PRECISION NOT NULL,
        lng DOUBLE PRECISION NOT NULL,
        last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );

      CREATE TABLE IF NOT EXISTS telemetry_logs (
        id BIGSERIAL PRIMARY KEY,
        bus_id VARCHAR(50) NOT NULL REFERENCES fleet(bus_id) ON DELETE CASCADE,
        lat DOUBLE PRECISION NOT NULL,
        lng DOUBLE PRECISION NOT NULL,
        speed DOUBLE PRECISION NOT NULL,
        heading DOUBLE PRECISION DEFAULT 0.0,
        latency_ms INT DEFAULT 20,
        recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );

      CREATE TABLE IF NOT EXISTS transactions (
        tx_id VARCHAR(50) PRIMARY KEY,
        passenger VARCHAR(150) NOT NULL,
        provider VARCHAR(50) DEFAULT 'Telebirr',
        account VARCHAR(50),
        amount VARCHAR(50) NOT NULL,
        bus_id VARCHAR(50) NOT NULL,
        station VARCHAR(150),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );

      CREATE TABLE IF NOT EXISTS active_delays (
        id VARCHAR(50) PRIMARY KEY,
        line VARCHAR(100) NOT NULL,
        delay_minutes INT NOT NULL,
        cause VARCHAR(255),
        location VARCHAR(150),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Add PostGIS geometry columns automatically if PostGIS is active
    if (hasPostGIS) {
      await db.query(`
        ALTER TABLE bus_stops ADD COLUMN IF NOT EXISTS geom geometry(Point, 4326);
        ALTER TABLE fleet ADD COLUMN IF NOT EXISTS geom geometry(Point, 4326);
        ALTER TABLE telemetry_logs ADD COLUMN IF NOT EXISTS geom geometry(Point, 4326);
      `);
    }

    console.log('[MIGRATION] Tables verified.');

    // 3. Migrate data from database.json with safe defaults
    const jsonPath = path.resolve(__dirname, 'database.json');
    if (fs.existsSync(jsonPath)) {
      const data = JSON.parse(fs.readFileSync(jsonPath, 'utf8'));

      // Seed stops
      if (Array.isArray(data.bus_stops)) {
        for (const s of data.bus_stops) {
          await db.query(`
            INSERT INTO bus_stops (id, name, lat, lng, stop_order)
            VALUES ($1, $2, $3, $4, $5)
            ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, lat = EXCLUDED.lat, lng = EXCLUDED.lng;
          `, [s.id, s.name, s.lat, s.lng, s.order || 1]);
        }
        console.log(`[SEED] Seeded ${data.bus_stops.length} bus stops.`);
      }

      // Seed fleet (with safe fallback for company & other fields)
      if (Array.isArray(data.fleet)) {
        for (const b of data.fleet) {
          await db.query(`
            INSERT INTO fleet (bus_id, company, driver, line, route_type, speed_kmh, capacity, fare_etb, next_stop, eta_minutes, status, lat, lng)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
            ON CONFLICT (bus_id) DO UPDATE SET
              company = EXCLUDED.company,
              speed_kmh = EXCLUDED.speed_kmh,
              next_stop = EXCLUDED.next_stop,
              eta_minutes = EXCLUDED.eta_minutes,
              status = EXCLUDED.status,
              lat = EXCLUDED.lat,
              lng = EXCLUDED.lng;
          `, [
            b.busId,
            b.company || 'Anbessa City Bus',
            b.driver || 'Assigned Driver',
            b.line || 'Line 4 Anbessa Express',
            b.routeType || 'Corridor Route',
            b.speedKmh ?? 20.0,
            b.capacity || '50%',
            b.fareETB ?? 5.00,
            b.nextStop || 'Megenagna Terminal',
            b.etaMinutes ?? 5,
            b.status || 'On Time',
            b.lat ?? 9.0197,
            b.lng ?? 38.7989
          ]);
        }
        console.log(`[SEED] Seeded ${data.fleet.length} pilot buses into PostgreSQL.`);
      }

      // Seed transactions
      if (Array.isArray(data.transactions)) {
        for (const t of data.transactions) {
          await db.query(`
            INSERT INTO transactions (tx_id, passenger, provider, account, amount, bus_id, station)
            VALUES ($1, $2, $3, $4, $5, $6, $7)
            ON CONFLICT (tx_id) DO NOTHING;
          `, [
            t.txId || ('TX-' + Math.floor(10000 + Math.random() * 90000)),
            t.passenger || 'Commuter',
            t.provider || 'Telebirr',
            t.account || '0911••••42',
            String(t.amount || '5.00 ETB'),
            t.busId || 'ANB-1042',
            t.station || 'Megenagna Terminal'
          ]);
        }
        console.log(`[SEED] Seeded ${data.transactions.length} transactions.`);
      }
    }

    // Update PostGIS geometries if enabled
    if (hasPostGIS) {
      await db.query(`UPDATE bus_stops SET geom = ST_SetSRID(ST_MakePoint(lng, lat), 4326);`);
      await db.query(`UPDATE fleet SET geom = ST_SetSRID(ST_MakePoint(lng, lat), 4326);`);
    }

    console.log('[SUCCESS] Database migration completed successfully!');
    process.exit(0);
  } catch (err) {
    console.error('[MIGRATION ERROR]:', err);
    process.exit(1);
  }
}

migrate();
