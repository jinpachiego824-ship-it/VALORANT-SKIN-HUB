# VALORANT SKIN HUB

Next.js 15 starter for personal VALORANT skin rankings, purchase planning and collection tracking.

## Current features
- Responsive dashboard and weapon library
- Personal top-three rankings per weapon
- Independent three-slot purchase wishlist
- Collection and mark-as-owned workflow
- Manual community skin entries
- Eight theme presets
- JSON backup export/import
- Browser-local persistence
- Supabase email/password sign-up and sign-in (when configured)
- Per-account cloud sync of the app data using a private RLS-protected row

## Run locally
Requires Node.js 20.9+.

```bash
npm install
npm run dev
```

Open http://localhost:3000.

## Enable accounts and cloud sync
1. Create a Supabase project.
2. Copy `.env.example` to `.env.local`.
3. Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` using the project's public URL and anon/publishable key.
4. In Supabase SQL Editor, run the complete `supabase/schema.sql` file.
5. In Supabase Authentication settings, configure the allowed redirect URLs for your local and deployed app.
6. Run locally and test account creation, sign-in, and data sync with two separate accounts.

Never put the Supabase service-role key in the frontend or commit `.env.local`. The app uses the anon key and database Row Level Security.

## Deploy publicly
1. Push the project to a GitHub repository.
2. Import it into Vercel.
3. Add the two `NEXT_PUBLIC_SUPABASE_*` environment variables in Vercel project settings.
4. Deploy and add the resulting domain to Supabase Auth's allowed redirect URLs.

A deployed URL is publicly accessible, but account and cloud features only work after the Supabase project is configured.

## Important data note
The bundled skin list is a small illustrative starter sample, not a complete or verified Riot catalogue. Prices, editions, variants, upgrade levels, release dates and images must be verified before describing the database as complete. Skin images and AI recognition are not implemented yet. X/Twitter importing needs a compliant integration.

VALORANT and Riot Games are trademarks of their respective owners. This is an unofficial fan project.
