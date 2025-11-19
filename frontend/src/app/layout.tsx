import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'WarryWorks LMS - Loan Management System',
  description: 'Enterprise-grade NBFC Loan Management System',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  )
}
