import { NextResponse } from 'next/server';
export async function POST() { return NextResponse.json({ error: 'Payments are not enabled. Together is currently in coordination-only pilot mode.' }, { status: 503 }); }
