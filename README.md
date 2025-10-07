# Field Report Hub

A personal field journal web application for logging outdoor activities (fishing, photography, hiking, etc.) with location tracking, weather data, and progress visualization.

## Tech Stack

- **Framework**: Next.js 14+ with App Router
- **Language**: TypeScript
- **Database**: Cloudflare D1 (SQLite)
- **Deployment**: Cloudflare Pages
- **Styling**: Tailwind CSS

## Getting Started

### Prerequisites

- Node.js 18+ installed
- Cloudflare account (for deployment)
- Wrangler CLI installed globally (optional)

### Local Development

1. Install dependencies:
```bash
npm install
```

2. Create a local D1 database:
```bash
npx wrangler d1 create field-reports-db
```

3. Update the `wrangler.toml` file with your database ID.

4. Initialize the database schema:
```bash
npx wrangler d1 execute field-reports-db --local --file=./schema/schema.sql
```

5. Run the development server:
```bash
npm run dev
```

6. Open [http://localhost:3000](http://localhost:3000) in your browser.

### Production Deployment

1. Create a production D1 database:
```bash
npx wrangler d1 create field-reports-db
```

2. Initialize the production database:
```bash
npx wrangler d1 execute field-reports-db --file=./schema/schema.sql
```

3. Deploy to Cloudflare Pages:
```bash
npx wrangler pages deploy
```

## Project Structure

```
field-report-hub/
├── app/                    # Next.js app directory
│   ├── api/               # API routes
│   ├── reports/           # Report pages
│   ├── map/               # Map view
│   ├── layout.tsx         # Root layout
│   └── page.tsx           # Home page
├── components/            # React components
├── lib/                   # Utilities and database client
├── schema/                # Database schema
└── public/                # Static assets
```

## Features

- ✅ Create and manage field reports
- ✅ Track location data
- ✅ Log weather conditions
- ✅ Activity tagging
- 🚧 Photo uploads with EXIF extraction
- 🚧 Fishing catch logs
- 🚧 Interactive map view
- 🚧 Timeline with filters
- 🚧 Dashboard statistics

## Development Notes

- This project uses Cloudflare Pages for deployment
- D1 database bindings are configured in `wrangler.toml`
- API routes use Edge Runtime for compatibility with Cloudflare Workers
- All data is stored in your personal Cloudflare D1 database

## License

MIT
