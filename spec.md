# Field Report Hub - Specification

## Project Overview
A personal field journal web application for logging outdoor activities (fishing, photography, hiking, etc.) with location tracking, weather data, and progress visualization.

## Tech Stack
- **Framework**: Next.js 14+ with App Router
- **Language**: TypeScript
- **Database**: Cloudflare D1 (SQLite)
- **Deployment**: Cloudflare Pages
- **Styling**: Tailwind CSS
- **Maps**: Leaflet with OpenStreetMap
- **Charts**: Recharts
- **Image Handling**: Sharp for EXIF extraction

## Core Features (MVP)

### 1. Field Reports (Main Entity)
Each report represents an outing/trip with:
- Title (string, required)
- Date/time (datetime, required)
- Location (latitude/longitude, optional)
- Location name (string, optional, e.g., "Lake Michigan - North Shore")
- Weather conditions (temperature, conditions, wind speed - can be manual entry for MVP)
- Activity tags (fishing, photography, hiking, camping, etc.)
- Notes (markdown text area)
- Created/updated timestamps

### 2. Fishing Logs (Child of Field Report)
- Species (string)
- Size/length (number with unit)
- Weight (number with unit, optional)
- Time caught
- Bait/lure used
- Water temperature (optional)
- Notes
- Photo reference (optional)

### 3. Photos
- Upload images
- Extract EXIF data (GPS, camera settings, timestamp)
- Associate with field report
- Display thumbnail grid
- Full-size view modal
- Store in Cloudflare R2 or as base64 in D1 for MVP

### 4. Map View
- Interactive map showing all field report locations
- Clickable markers with report preview
- Filter by activity type
- Color-coded by activity or date range

### 5. Timeline View
- Chronological list of all field reports
- Filter by date range, activity type, location
- Search by title or notes content
- Quick stats (total trips, total catches, etc.)

### 6. Individual Report View
- Display all report details
- Show fishing catches in a table
- Photo gallery
- Map showing exact location
- Weather snapshot
- Edit/delete controls

## Database Schema

### Tables
```sql
-- Field Reports
CREATE TABLE reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  date TEXT NOT NULL,
  latitude REAL,
  longitude REAL,
  location_name TEXT,
  temperature REAL,
  weather_conditions TEXT,
  wind_speed REAL,
  notes TEXT,
  tags TEXT, -- JSON array as string
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

-- Fishing Catches
CREATE TABLE catches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  report_id INTEGER NOT NULL,
  species TEXT NOT NULL,
  length REAL,
  length_unit TEXT DEFAULT 'inches',
  weight REAL,
  weight_unit TEXT DEFAULT 'lbs',
  time_caught TEXT,
  bait TEXT,
  water_temp REAL,
  notes TEXT,
  photo_id INTEGER,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
);

-- Photos
CREATE TABLE photos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  report_id INTEGER NOT NULL,
  filename TEXT NOT NULL,
  data TEXT, -- base64 or R2 URL
  exif_data TEXT, -- JSON as string
  latitude REAL,
  longitude REAL,
  taken_at TEXT,
  camera_make TEXT,
  camera_model TEXT,
  lens TEXT,
  focal_length REAL,
  aperture TEXT,
  shutter_speed TEXT,
  iso INTEGER,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (report_id) REFERENCES reports(id) ON DELETE CASCADE
);
UI/UX Requirements
Layout

Responsive design (mobile-first)
Navigation: Home, New Report, Map, Timeline
Dark mode optional (but nice to have)

Home Dashboard

Recent reports (last 5-10)
Quick stats cards:

Total trips this year
Total fish caught
Most visited location
Photos taken


Quick action button: "New Field Report"

New Report Form

Step 1: Basic info (title, date, location)

Manual lat/lng entry or address search


Step 2: Activity-specific data

If "fishing" tag selected, show fishing log form
Add multiple catches to one report


Step 3: Photos

Drag-and-drop upload
Auto-extract EXIF
Manual photo description/notes


Step 4: Additional notes

Map View

Full-screen map
Clustered markers for close locations
Sidebar with report list
Click marker to highlight in sidebar
Click sidebar item to focus map

Technical Requirements
Cloudflare Integration

Use Wrangler for local D1 development
Environment setup for local vs production
Binding configuration in wrangler.toml

API Routes (Next.js Route Handlers)

GET /api/reports - List all reports (with filters)
POST /api/reports - Create new report
GET /api/reports/[id] - Get single report
PUT /api/reports/[id] - Update report
DELETE /api/reports/[id] - Delete report
POST /api/catches - Add catch to report
POST /api/photos - Upload photo
GET /api/stats - Dashboard statistics

Photo Storage (MVP Approach)

Store photos as base64 strings in D1 for MVP
Limit photo size to 1MB per image
Future: Migrate to Cloudflare R2

EXIF Extraction

Use sharp or exif-parser library
Extract on upload (server-side)
Store relevant fields in photos table

Development Phases
Phase 1: MVP

 Project setup with Next.js + Cloudflare
 D1 database schema
 Basic CRUD for reports
 Simple form to create report
 List view of reports
 Individual report view

Phase 2: Core Features

 Fishing log functionality
 Photo upload with EXIF
 Map integration
 Timeline with filters

Phase 3: Polish

 Dashboard with stats
 Search functionality
 Export report to PDF/markdown
 Improved mobile UX

File Structure
field-report-hub/
├── app/
│   ├── layout.tsx
│   ├── page.tsx (Dashboard)
│   ├── reports/
│   │   ├── page.tsx (Timeline)
│   │   ├── new/page.tsx
│   │   └── [id]/page.tsx
│   ├── map/page.tsx
│   └── api/
│       ├── reports/route.ts
│       ├── catches/route.ts
│       └── photos/route.ts
├── components/
│   ├── ReportCard.tsx
│   ├── FishingLogForm.tsx
│   ├── PhotoUpload.tsx
│   ├── Map.tsx
│   └── ...
├── lib/
│   ├── db.ts (D1 client)
│   ├── exif.ts
│   └── utils.ts
├── public/
├── wrangler.toml
├── package.json
└── tsconfig.json
Initial Prompt for Claude Code
"Create a Next.js application following this spec. Start with the basic project structure, D1 database setup with the schema provided, and a simple home page with navigation. Set up Cloudflare Pages compatibility with wrangler.toml configuration. Use TypeScript and Tailwind CSS."
Notes

Keep it simple for MVP - we can add complexity later
Focus on mobile usability since it'll be used in the field
Privacy-first: no analytics, no third-party tracking
All data stays in user's Cloudflare account
