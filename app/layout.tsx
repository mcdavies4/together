import type { Metadata } from 'next';
import './globals.css';
import { Header } from '@/components/header';
export const metadata: Metadata = {
  title: { default: 'Together — Make plans. Pool together.', template: '%s | Together' },
  description: 'A simpler way to organise group occasions and coordinate contributions.',
  applicationName: 'Together'
};
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en-GB"><body><Header />{children}<footer className="footer"><div className="container footer-inner"><span>© {new Date().getFullYear()} Together</span><span>Make plans. Pool together. Enjoy more.</span><a href="mailto:hello@together.example">Contact</a></div></footer></body></html>;
}
