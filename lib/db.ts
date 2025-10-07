export interface Env {
  DB: D1Database;
}

export interface Report {
  id: number;
  title: string;
  date: string;
  latitude?: number;
  longitude?: number;
  location_name?: string;
  temperature?: number;
  weather_conditions?: string;
  wind_speed?: number;
  notes?: string;
  tags?: string;
  created_at: string;
  updated_at: string;
}

export interface Catch {
  id: number;
  report_id: number;
  species: string;
  length?: number;
  length_unit: string;
  weight?: number;
  weight_unit: string;
  time_caught?: string;
  bait?: string;
  water_temp?: number;
  notes?: string;
  photo_id?: number;
  created_at: string;
}

export interface Photo {
  id: number;
  report_id: number;
  filename: string;
  data?: string;
  exif_data?: string;
  latitude?: number;
  longitude?: number;
  taken_at?: string;
  camera_make?: string;
  camera_model?: string;
  lens?: string;
  focal_length?: number;
  aperture?: string;
  shutter_speed?: string;
  iso?: number;
  created_at: string;
}

export function getDb(): D1Database {
  // This will be replaced with actual D1 binding in production
  // For local development, we'll use wrangler dev
  if (typeof (globalThis as any).DB !== 'undefined') {
    return (globalThis as any).DB;
  }
  throw new Error('DB binding not found. Make sure you are running with wrangler dev or in Cloudflare Pages environment.');
}
