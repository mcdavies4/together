'use server';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { requireUser } from '@/lib/auth';
export async function createGroup(formData: FormData) {
  const { supabase, user } = await requireUser();
  const name = String(formData.get('name') || '').trim();
  const description = String(formData.get('description') || '').trim();
  if (name.length < 2) redirect('/groups/new?error=Please%20enter%20a%20group%20name.');
  const { data, error } = await supabase.from('groups').insert({ name, description: description || null, created_by: user.id }).select('id').single();
  if (error) redirect(`/groups/new?error=${encodeURIComponent(error.message)}`);
  const { error: memberError } = await supabase.from('group_members').insert({ group_id: data.id, user_id: user.id, role: 'admin', status: 'active' });
  if (memberError) redirect(`/groups/new?error=${encodeURIComponent(memberError.message)}`);
  revalidatePath('/dashboard');
  redirect(`/groups/${data.id}`);
}
