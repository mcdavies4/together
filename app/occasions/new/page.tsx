import Link from 'next/link';
import { createOccasion } from '@/lib/actions/occasions';
import { requireUser } from '@/lib/auth';

export default async function NewOccasionPage({ searchParams }: { searchParams: Promise<{ error?: string }> }) {
  const p = await searchParams;
  const { supabase, user } = await requireUser();
  const { data: groups } = await supabase.from('group_members').select('groups(id,name)').eq('user_id', user.id).eq('status', 'active');
  return <main className="page-shell"><div className="container form-wrap"><div className="form-card">
    <span className="eyebrow">Make a plan</span><h1>Create an occasion</h1><p>Set the goal and invite your people to take part.</p>
    {p.error && <div className="form-error">{p.error}</div>}
    <form action={createOccasion}>
      <div className="field"><label htmlFor="title">What's the occasion?</label><input id="title" name="title" placeholder="Maya's birthday dinner" required minLength={3}/></div>
      <div className="field"><label htmlFor="description">Tell everyone about it</label><textarea id="description" name="description" placeholder="A few details about the plan..."/></div>
      <div className="form-grid">
        <div className="field"><label htmlFor="category">Category</label><select id="category" name="category"><option value="dinner">Dinner</option><option value="birthday">Birthday</option><option value="trip">Trip / holiday</option><option value="outing">Day out</option><option value="celebration">Celebration</option><option value="other">Other</option></select></div>
        <div className="field"><label htmlFor="target_amount">Target amount (£)</label><input id="target_amount" name="target_amount" type="number" min="1" step="0.01" placeholder="400.00" required/></div>
      </div>
      <div className="form-grid">
        <div className="field"><label htmlFor="contribution_mode">Contribution style</label><select id="contribution_mode" name="contribution_mode"><option value="flexible">Flexible amount</option><option value="suggested">Suggested amount</option><option value="equal">Equal contribution</option></select></div>
        <div className="field"><label htmlFor="deadline">Collection deadline</label><input id="deadline" name="deadline" type="date" min={new Date().toISOString().slice(0,10)}/></div>
      </div>
      <div className="field"><label htmlFor="payment_mode">How should contributions be paid out?</label>
        <select id="payment_mode" name="payment_mode" defaultValue="immediate">
          <option value="immediate">Pay as you go — recipient receives contributions as they arrive</option>
          <option value="target">Build towards a target — release when the target conditions are met</option>
        </select>
        <p className="field-hint">This records your preferred arrangement. Real payments and payouts are not active yet and depend on provider approval.</p>
      </div>
      <div className="field"><label htmlFor="group_id">Add to a group (optional)</label><select id="group_id" name="group_id"><option value="">Personal occasion</option>{groups?.map((g: any) => <option key={g.groups.id} value={g.groups.id}>{g.groups.name}</option>)}</select></div>
      <div className="notice" style={{margin:'15px 0'}}>Together is currently in pledge-only mode. This choice saves your intended payout arrangement; it does not collect, hold or transfer money.</div>
      <button className="button">Create occasion</button> <Link className="button button-secondary" href="/dashboard">Cancel</Link>
    </form>
  </div></div></main>;
}
