import { createClient } from "npm:@supabase/supabase-js@2";

const STUDENT_EMAIL_DOMAIN = "students.rafiq.app";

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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) return json({ error: "unauthorized" }, 401);

  const url = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  // 1) Only an active sheikh may call this function
  const caller = createClient(url, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: isSheikh, error: roleErr } = await caller.rpc("is_sheikh");
  if (roleErr || isSheikh !== true) return json({ error: "forbidden" }, 403);

  // 2) Validate input
  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const fullName = String(body.full_name ?? "").trim();
  const username = String(body.username ?? "").trim().toLowerCase();
  const password = String(body.password ?? "");
  const monthlyFee = Number(body.monthly_fee ?? 0);

  if (!fullName) return json({ error: "validation", message: "الاسم مطلوب" }, 400);
  if (!/^[a-z0-9._-]{3,30}$/.test(username)) {
    return json({
      error: "validation",
      message: "اسم المستخدم يجب أن يكون 3-30 حرفًا إنجليزيًا أو أرقامًا",
    }, 400);
  }
  if (password.length < 6) {
    return json({
      error: "validation",
      message: "كلمة المرور يجب ألا تقل عن 6 أحرف",
    }, 400);
  }
  if (!Number.isFinite(monthlyFee) || monthlyFee < 0) {
    return json({ error: "validation", message: "قيمة الاشتراك غير صحيحة" }, 400);
  }

  // 3) Create the auth user, then the student row
  const admin = createClient(url, serviceKey);
  const email = `${username}@${STUDENT_EMAIL_DOMAIN}`;

  const { data: created, error: createErr } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { full_name: fullName, phone: body.phone ?? null },
  });

  if (createErr || !created.user) {
    const taken = createErr?.code === "email_exists" ||
      /already/i.test(createErr?.message ?? "");
    return json(
      {
        error: taken ? "username_taken" : "create_user_failed",
        message: taken ? "اسم المستخدم مستخدم بالفعل" : createErr?.message,
      },
      taken ? 409 : 500,
    );
  }

  const { data: student, error: insertErr } = await admin
    .from("students")
    .insert({
      profile_id: created.user.id,
      username,
      full_name: fullName,
      phone: body.phone ?? null,
      birth_date: body.birth_date ?? null,
      monthly_fee: monthlyFee,
      guardian_name: body.guardian_name ?? null,
      guardian_phone: body.guardian_phone ?? null,
      notes: body.notes ?? null,
    })
    .select("id")
    .single();

  if (insertErr) {
    // roll back so we never leave an orphan login
    await admin.auth.admin.deleteUser(created.user.id);
    return json({ error: "student_insert_failed", message: insertErr.message }, 500);
  }

  return json({ student_id: student.id, username, email }, 201);
});