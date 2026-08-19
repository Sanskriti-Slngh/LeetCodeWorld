import type { Metadata } from "next";
import { GameProviders } from "@/components/providers/GameProviders";
import "./globals.css";

export const metadata: Metadata = {
  title: "LeetCode Worlds",
  description: "Third-person algorithmic worlds built for the Ramp Hackathon.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className="h-full antialiased">
      <body className="min-h-full flex flex-col">
        <GameProviders>{children}</GameProviders>
      </body>
    </html>
  );
}
