const SUPABASE_URL = process.env.SUPABASE_URL || 'https://rnxfoozhfiijcxlouzla.supabase.co';
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJueGZvb3poZmlpamN4bG91emxhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTgyOTQ4MzIsImV4cCI6MjExMzg3MDgzMn0.mMfdHaGJLisXrO-XqbR4bYECBG6ZqqDiffGWJ-Xkhb0';

export default async function handler(req, res) {
  const url = SUPABASE_URL.replace(/\/$/, '') + '/rest/v1/categories?select=id&limit=1';
  try {
    const r = await fetch(url, {
      headers: {
        apikey: SUPABASE_ANON_KEY,
        Authorization: 'Bearer ' + SUPABASE_ANON_KEY,
      },
    });
    const ok = r.ok;
    const body = await r.text().catch(() => '');
    res.status(ok ? 200 : 502).json({
      ok,
      status: r.status,
      pingedAt: new Date().toISOString(),
      supabase: SUPABASE_URL,
      body: body.slice(0, 200),
    });
  } catch (err) {
    res.status(500).json({
      ok: false,
      error: String(err && err.message || err),
      pingedAt: new Date().toISOString(),
      supabase: SUPABASE_URL,
    });
  }
}
