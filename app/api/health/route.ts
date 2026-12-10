import { NextResponse } from 'next/server';
export async function GET() { return NextResponse.json({ status: 'ok', app: 'together', paymentsMode: 'disabled', paymentsEnabled: false }); }
