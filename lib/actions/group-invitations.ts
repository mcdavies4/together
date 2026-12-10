'use server';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { requireUser } from '@/lib/auth';
export async function inviteGroupMember(formData: FormData) {
  const {supabase}=await requireUser(); const groupId=String(formData.get('group_id')||''); const email=String(formData.get('email')||'').trim();
  const {error}=await supabase.rpc('invite_group_member',{target_group:groupId,invite_email:email});
  if(error) redirect(`/groups/${groupId}?error=${encodeURIComponent(error.message)}`);
  revalidatePath(`/groups/${groupId}`); redirect(`/groups/${groupId}?message=Invitation%20added.`);
}
export async function acceptGroupInvitation(formData: FormData) {
  const {supabase}=await requireUser(); const groupId=String(formData.get('group_id')||'');
  const {error}=await supabase.rpc('accept_group_invitation',{target_group:groupId});
  if(error) redirect(`/dashboard?error=${encodeURIComponent(error.message)}`);
  revalidatePath('/dashboard'); redirect(`/groups/${groupId}`);
}
