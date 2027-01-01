// حط هنا بيانات مشروعك من Supabase > Settings > API
const SUPABASE_URL = "https://nzprkqnznvmnyvzymxtg.supabase.co";
const SUPABASE_KEY = "sb_publishable_gOcqMZi20rHG64H1GSTygA_oqImib3q";
const WHATSAPP = "201009322831";
const NAME = "AL BATAL";
const db = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
const esc = s => String(s ?? "").replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
