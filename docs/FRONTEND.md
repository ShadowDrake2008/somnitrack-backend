# Connect existing SomniTrack frontend
After migration and backend tests, create `.env` in the existing frontend directory (not backend):

```
VITE_API_BASE_URL=http://localhost:5000
VITE_USE_MOCK_API=false
VITE_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_KEY
```

Do not include `/api` in base URL because the existing service adapter appends it. Both apps must use the same Supabase project. Do not put service-role or Gemini key in VITE variables. Restart both servers. Register or sign in with an actual Supabase account (confirm email if enabled); the mock account is not a real identity. Use an earlier completed session for persistence. Verify UI data, refresh, edit/delete, timezone, preferences and mode label; use separate user to confirm isolation. Check browser Network tab for Authorization and envelopes but never share token screenshots. If frontend CSV export requests more than 100 records at once, paginate the export through the contract; inspect existing UI before release. For production replace base URL with Render URL, configure allowed Vercel origin, set Supabase redirect allowlist, rebuild Vercel. Set mock flag true and restart to return to original local demo; mock records are not automatically migrated.
