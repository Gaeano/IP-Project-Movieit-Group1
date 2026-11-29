# Supabase setup

1. In the Supabase dashboard for the MovieIT project, open **SQL Editor** and run [`schema.sql`](schema.sql). The existing app tables (`scheduled_movie_nights`, `watch_logs`, and `reviews`, along with preferences and watchlist tables) must already be present. This script adds the pending-review table and its sync, backfill, and review submission logic. Re-run it after schema changes; it backfills pending review rows for existing scheduled nights.
2. Put that project's API URL and **publishable** (or legacy anon) key in the local `app.env` file as `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
3. Sign in to MovieIT before saving to the personal watchlist or planner. Watchlist upserts use the `(user_id, tmdb_id)` key.

The key currently present in the local environment was rejected by the configured project with HTTP 401 during a read-only REST check. Replace it with a current key from **Project Settings → API Keys** before validating writes. Never put a `service_role` or secret key in the Flutter app.
