import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) return json({ error: "unauthorized" }, 401);

  const url = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: isSheikh, error: roleErr } = await caller.rpc("is_sheikh");
  if (roleErr || isSheikh !== true) return json({ error: "forbidden" }, 403);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const studentId = String(body.student_id ?? "");
  const password = String(body.new_password ?? "");
  if (!UUID.test(studentId)) {
    return json({ error: "validation", message: "معرّف الطالب غير صحيح" }, 400);
  }
  if (password.length < 6) {
    return json({
      error: "validation",
      message: "كلمة المرور يجب ألا تقل عن 6 أحرف",
    }, 400);
  }

  const admin = createClient(url, serviceKey);
  const { data: student } = await admin
    .from("students")
    .select("profile_id")
    .eq("id", studentId)
    .maybeSingle();

  if (!student?.profile_id) {
    return json({ error: "not_found", message: "الطالب غير موجود" }, 404);
  }

  const { error } = await admin.auth.admin.updateUserById(student.profile_id, {
    password,
  });
  if (error) return json({ error: "update_failed", message: error.message }, 500);

  return json({ ok: true });
});