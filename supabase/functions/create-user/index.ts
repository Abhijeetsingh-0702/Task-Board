import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const reply = (body: unknown, status = 200) => Response.json(body, { status, headers: cors });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const token = req.headers.get("Authorization")?.replace("Bearer ", "") ?? "";
  const { data: { user } } = await db.auth.getUser(token);
  if (!user) return reply({ error: "Please log in" }, 401);
  const { data: me } = await db.from("profiles").select("role").eq("id", user.id).single();
  if (me?.role !== 1) return reply({ error: "Super admin only" }, 403);
  const { name, email, password } = await req.json();
  const { error } = await db.auth.admin.createUser({
    email, password, email_confirm: true, user_metadata: { name },
  });
  return error ? reply({ error: error.message }, 400) : reply({ ok: true });
});
