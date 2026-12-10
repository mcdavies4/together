'use server';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';
import { requireUser } from '@/lib/auth';
import { toPence } from '@/lib/utils';

export async function createOccasion(formData: FormData) {
  const { supabase, user } = await requireUser();
  const title = String(formData.get('title') || '').trim();
  const description = String(formData.get('description') || '').trim();
  const category = String(formData.get('category') || 'other');
  const contributionMode = String(formData.get('contribution_mode') || 'flexible');
  const paymentMode = String(formData.get('payment_mode') || 'immediate');
  const destinationType = String(formData.get('destination_type') || 'organiser');
  const groupId = String(formData.get('group_id') || '').trim() || null;
  const deadlineRaw = String(formData.get('deadline') || '').trim();
  const targetAmount = (() => {
    try { return toPence(String(formData.get('target_amount') || '')); }
    catch { redirect('/occasions/new?error=Enter%20a%20valid%20target%20amount.'); }
  })();
  if (title.length < 3) redirect('/occasions/new?error=Please%20enter%20an%20occasion%20title.');
  if (!['equal', 'suggested', 'flexible'].includes(contributionMode)) redirect('/occasions/new?error=Invalid%20contribution%20method.');
  if (!['immediate', 'target'].includes(paymentMode)) redirect('/occasions/new?error=Invalid%20payment%20release%20choice.');
  if (!['organiser', 'merchant'].includes(destinationType)) redirect('/occasions/new?error=Invalid%20payment%20destination.');
  if (destinationType === 'merchant') redirect('/occasions/new?error=Merchant%20payments%20are%20not%20available%20yet.%20Choose%20organiser%20for%20the%20pilot.');
  const { data, error } = await supabase.from('occasions').insert({
    organiser_id: user.id, group_id: groupId, title, description: description || null,
    category, target_amount: targetAmount, currency: 'GBP', contribution_mode: contributionMode,
    payment_mode: paymentMode, destination_type: destinationType,
    deadline: deadlineRaw ? new Date(`${deadlineRaw}T23:59:00`).toISOString() : null,
    status: 'collecting'
  }).select('id').single();
  if (error) redirect(`/occasions/new?error=${encodeURIComponent(error.message)}`);
  revalidatePath('/dashboard');
  redirect(`/occasions/${data.id}`);
}
