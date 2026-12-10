import Link from 'next/link';
import { UsersRound } from 'lucide-react';
import { getUser } from '@/lib/auth';
import { signOut } from '@/lib/actions/auth';
export async function Header() {
  let user = null;
  try { ({ user } = await getUser()); } catch { /* Supabase is configured after deployment setup. */ }
  return <header className="site-header"><div className="container nav"><Link href="/" className="brand"><span className="brand-mark"><UsersRound size={19}/></span>Together</Link><nav><Link href="/how-it-works">How it works</Link>{user ? <><Link href="/dashboard">Dashboard</Link><form action={signOut}><button className="nav-signout">Sign out</button></form></> : <><Link href="/login">Log in</Link><Link href="/register" className="button button-small">Get started</Link></>}</nav></div></header>;
}
