import type { Metadata, Viewport } from "next";
import "./globals.css";

export const metadata: Metadata = {
  metadataBase: new URL("https://dead-signal-akind.akind10.chatgpt.site"),
  title: {
    default: "Midnight Diner Rush",
    template: "%s · Midnight Diner Rush",
  },
  description:
    "An original single-player pixel-art kitchen game built in Godot for web and mobile.",
  icons: {
    icon: "/game/index.icon.png",
    apple: "/game/index.apple-touch-icon.png",
  },
  openGraph: {
    type: "website",
    title: "Midnight Diner Rush",
    description: "Chop fast. Cook smart. Keep the plates moving.",
    images: [
      {
        url: "/og.png",
        width: 1200,
        height: 630,
        alt: "Midnight Diner Rush pixel-art kitchen",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "Midnight Diner Rush",
    description: "Chop fast. Cook smart. Keep the plates moving.",
    images: ["/og.png"],
  },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#102328",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
