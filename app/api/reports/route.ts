import { NextRequest, NextResponse } from 'next/server';
import { getDb, Report } from '@/lib/db';

export const runtime = 'edge';

// GET /api/reports - List all reports
export async function GET(request: NextRequest) {
  try {
    const db = getDb();
    const { searchParams } = new URL(request.url);

    // Build query with optional filters
    let query = 'SELECT * FROM reports ORDER BY date DESC';
    const params: any[] = [];

    // Add tag filter if provided
    const tag = searchParams.get('tag');
    if (tag) {
      query = 'SELECT * FROM reports WHERE tags LIKE ? ORDER BY date DESC';
      params.push(`%"${tag}"%`);
    }

    const result = await db.prepare(query).bind(...params).all();

    return NextResponse.json({
      reports: result.results as Report[],
      success: true
    });
  } catch (error) {
    console.error('Error fetching reports:', error);
    return NextResponse.json(
      { error: 'Failed to fetch reports', success: false },
      { status: 500 }
    );
  }
}

// POST /api/reports - Create new report
export async function POST(request: NextRequest) {
  try {
    const db = getDb();
    const body = await request.json();

    const {
      title,
      date,
      latitude,
      longitude,
      location_name,
      temperature,
      weather_conditions,
      wind_speed,
      notes,
      tags
    } = body;

    if (!title || !date) {
      return NextResponse.json(
        { error: 'Title and date are required', success: false },
        { status: 400 }
      );
    }

    const tagsJson = tags ? JSON.stringify(tags) : null;

    const result = await db
      .prepare(
        `INSERT INTO reports (
          title, date, latitude, longitude, location_name,
          temperature, weather_conditions, wind_speed, notes, tags
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
      )
      .bind(
        title,
        date,
        latitude || null,
        longitude || null,
        location_name || null,
        temperature || null,
        weather_conditions || null,
        wind_speed || null,
        notes || null,
        tagsJson
      )
      .run();

    if (!result.success) {
      throw new Error('Failed to create report');
    }

    // Fetch the created report
    const createdReport = await db
      .prepare('SELECT * FROM reports WHERE id = ?')
      .bind(result.meta.last_row_id)
      .first();

    return NextResponse.json({
      report: createdReport,
      success: true
    }, { status: 201 });
  } catch (error) {
    console.error('Error creating report:', error);
    return NextResponse.json(
      { error: 'Failed to create report', success: false },
      { status: 500 }
    );
  }
}
