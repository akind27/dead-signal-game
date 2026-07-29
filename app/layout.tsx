import type { Metadata, Viewport } from "next";
import "./globals.css";

export const metadata: Metadata = {
  metadataBase: new URL("https://dead-signal-akind.akind10.chatgpt.site"),
  title: {
    default: "Dead Signal",
    template: "%s · Dead Signal",
  },
  description:
    "An original single-player paranormal dispatch arcade game built in Godot for web and mobile.",
  icons: {
    icon: "/game/index.icon.png",
    apple: "/game/index.apple-touch-icon.png",
  },
  openGraph: {
    type: "website",
    title: "Dead Signal",
    description: "One operator. One shift. Keep the signal moving.",
    images: [
      {
        url: "/og.png",
        width: 1200,
        height: 630,
        alt: "Dead Signal: Signal Shift",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "Dead Signal",
    description: "One operator. One shift. Keep the signal moving.",
    images: ["/og.png"],
  },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#11151b",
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
