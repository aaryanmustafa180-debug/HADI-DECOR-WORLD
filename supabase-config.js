// HADI DECOR WORLD Supabase public client configuration
// Publishable keys are designed for browser use. Never put a secret/service_role key here.
const HDW_SUPABASE_URL = "https://vquuueqksefthrbkyfvv.supabase.co";
const HDW_SUPABASE_PUBLISHABLE_KEY = "sb_publishable_pi9ri5Mryh-1jnestTl21Q_XaH8KwvF";
if (!window.supabase) throw new Error("Supabase library did not load.");
window.hdwSupabase = window.supabase.createClient(HDW_SUPABASE_URL, HDW_SUPABASE_PUBLISHABLE_KEY);
