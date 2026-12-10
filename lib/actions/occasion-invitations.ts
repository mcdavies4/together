'use server';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { requireUser } from '@/lib/auth';
export async function acceptOccasionInvitation(formData: FormData) {
  const {supabase}=await requireUser(); const occasionId=String(formData.get('occasion_id')||'');
  const {error}=await supabase.rpc('accept_occasion_invitation',{target_occasion:occasionId});
  if(error) redirect(`/dashboard?error=${encodeURIComponent(error.message)}`);
  revalidatePath('/dashboard'); redirect(`/occasions/${occasionId}`);
}
