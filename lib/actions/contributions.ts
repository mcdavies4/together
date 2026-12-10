'use server';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { requireUser } from '@/lib/auth';
import { toPence } from '@/lib/utils';
export async function recordContribution(formData: FormData) {
  const {supabase,user}=await requireUser();
  const occasionId=String(formData.get('occasion_id')||'');
  const note=String(formData.get('note')||'').trim();
  const amount=(()=>{try{return toPence(String(formData.get('amount')||''));}catch{redirect(`/occasions/${occasionId}?error=Enter%20a%20valid%20amount.`);}})();
  const {error}=await supabase.from('contributions').insert({occasion_id:occasionId,user_id:user.id,amount,currency:'GBP',status:'pending',note:note||null});
  if(error) redirect(`/occasions/${occasionId}?error=${encodeURIComponent(error.message)}`);
  revalidatePath(`/occasions/${occasionId}`); redirect(`/occasions/${occasionId}?message=Your%20contribution%20pledge%20was%20recorded.`);
}
