import { handleSchedule } from "@vercel/schedules";

// Supabase pauses Free Plan projects after about a week without enough database
// activity. Vercel runs this function on the schedule in vercel.json and it
// reads a few public tables, so the project stays active between visitors.
//
// Private function: it has no public URL, so no secret is needed. It uses the
// anon key and only reads what the site already shows.
const TABLES = ["profile", "projects", "experiences", "technologies"];

async function readOneRow(baseUrl: string, anonKey: string, table: string) {
  const response = await fetch(`${baseUrl}/rest/v1/${table}?select=id&limit=1`, {
    headers: { apikey: anonKey },
    signal: AbortSignal.timeout(8000),
  });
  if (!response.ok) throw new Error(`${table}: HTTP ${response.status}`);
  const rows = (await response.json()) as unknown[];
  if (rows.length === 0) throw new Error(`${table}: no rows returned`);
}

export const POST = handleSchedule(async () => {
  const baseUrl = process.env.VITE_SUPABASE_URL?.trim()
    .replace(/\/(rest|auth|storage|graphql)\/v1\/?$/, "")
    .replace(/\/+$/, "");
  const anonKey = process.env.VITE_SUPABASE_ANON_KEY?.trim();
  if (!baseUrl || !anonKey) {
    throw new Error("Missing VITE_SUPABASE_URL or VITE_SUPABASE_ANON_KEY.");
  }

  // Throwing marks the run as failed in Vercel → Observability → Schedules.
  await Promise.all(TABLES.map((table) => readOneRow(baseUrl, anonKey, table)));
  console.log(`Supabase is awake: read ${TABLES.length} tables.`);
});
