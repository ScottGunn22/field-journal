import { NextRequest, NextResponse } from 'next/server';
import { getDb, Report } from '@/lib/db';

export const runtime = 'edge';

// GET /api/reports/[id] - Get single report
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const db = getDb();
    const { id } = await params;

    const report = await db
      .prepare('SELECT * FROM reports WHERE id = ?')
      .bind(id)
      .first<Report>();

    if (!report) {
      return NextResponse.json(
        { error: 'Report not found', success: false },
        { status: 404 }
      );
    }

    // Also fetch related catches and photos
    const catches = await db
      .prepare('SELECT * FROM catches WHERE report_id = ?')
      .bind(id)
      .all();

    const photos = await db
      .prepare('SELECT * FROM photos WHERE report_id = ?')
      .bind(id)
      .all();

    return NextResponse.json({
      report,
      catches: catches.results,
      photos: photos.results,
      success: true
    });
  } catch (error) {
    console.error('Error fetching report:', error);
    return NextResponse.json(
      { error: 'Failed to fetch report', success: false },
      { status: 500 }
    );
  }
}

// PUT /api/reports/[id] - Update report
export async function PUT(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const db = getDb();
    const { id } = await params;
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

    const tagsJson = tags ? JSON.stringify(tags) : null;

    const result = await db
      .prepare(
        `UPDATE reports SET
          title = ?, date = ?, latitude = ?, longitude = ?,
          location_name = ?, temperature = ?, weather_conditions = ?,
          wind_speed = ?, notes = ?, tags = ?,
          updated_at = CURRENT_TIMESTAMP
        WHERE id = ?`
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
        tagsJson,
        id
      )
      .run();

    if (!result.success) {
      throw new Error('Failed to update report');
    }

    // Fetch updated report
    const updatedReport = await db
      .prepare('SELECT * FROM reports WHERE id = ?')
      .bind(id)
      .first();

    return NextResponse.json({
      report: updatedReport,
      success: true
    });
  } catch (error) {
    console.error('Error updating report:', error);
    return NextResponse.json(
      { error: 'Failed to update report', success: false },
      { status: 500 }
    );
  }
}

// DELETE /api/reports/[id] - Delete report
export async function DELETE(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const db = getDb();
    const { id } = await params;

    const result = await db
      .prepare('DELETE FROM reports WHERE id = ?')
      .bind(id)
      .run();

    if (!result.success) {
      throw new Error('Failed to delete report');
    }

    return NextResponse.json({
      success: true,
      message: 'Report deleted successfully'
    });
  } catch (error) {
    console.error('Error deleting report:', error);
    return NextResponse.json(
      { error: 'Failed to delete report', success: false },
      { status: 500 }
    );
  }
}
