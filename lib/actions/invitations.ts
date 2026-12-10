'use server';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { requireUser } from '@/lib/auth';
export async function inviteMember(formData: FormData) {
  const { supabase } = await requireUser();
  const occasionId = String(formData.get('occasion_id') || '');
  const email = String(formData.get('email') || '').trim();
  if (!occasionId || !email.includes('@')) redirect(`/occasions/${occasionId}?error=Enter%20a%20valid%20email%20address.`);
  const { error } = await supabase.rpc('invite_registered_member', { target_occasion: occasionId, invite_email: email });
  if (error) redirect(`/occasions/${occasionId}?error=${encodeURIComponent(error.message)}`);
  revalidatePath(`/occasions/${occasionId}`);
  redirect(`/occasions/${occasionId}?message=Invitation%20added.`);
}
