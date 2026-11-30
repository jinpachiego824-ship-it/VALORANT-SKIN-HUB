import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "VALORANT SKIN HUB",
  description: "Dein persönlicher VALORANT Skin Manager",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="de">
      <body>{children}</body>
    </html>
  );
}
