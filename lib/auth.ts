import { redirect } from 'next/navigation';
import { createClient } from '@/lib/supabase/server';
export async function getUser() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  return { supabase, user };
}
export async function requireUser() {
  const result = await getUser();
  if (!result.user) redirect('/login');
  return result as typeof result & { user: NonNullable<typeof result.user> };
}
