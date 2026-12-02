
import "./globals.css";

export const metadata = {
  title: "Bengkel Motor",
  description: "Sistem Manajemen Bengkel dan Sparepart"
};

export default function RootLayout({
  children
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="id">
      <body>{children}</body>
    </html>
  );
}
