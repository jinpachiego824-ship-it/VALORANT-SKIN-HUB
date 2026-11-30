import './globals.css';
import type { Metadata } from 'next';
export const metadata: Metadata = { title: 'VALORANT SKIN HUB', description: 'Your skins. Your ranking. Your collection.' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="de"><body>{children}</body></html>; }
