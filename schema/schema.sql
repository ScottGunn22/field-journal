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
