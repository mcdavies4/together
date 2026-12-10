import Link from 'next/link';
import { Plus } from 'lucide-react';
export function EmptyState({ title, description, href, action }: { title: string; description: string; href: string; action: string }) {
  return <div className="empty-state"><div className="empty-icon"><Plus size={22}/></div><h3>{title}</h3><p>{description}</p><Link className="button" href={href}>{action}</Link></div>;
}
