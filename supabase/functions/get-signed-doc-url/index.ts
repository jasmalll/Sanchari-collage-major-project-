// Edge Function: get-signed-doc-url
//
// POST { "bucket": "organizer-documents" | "booking-documents", "path": "<object path>" }
// Authorization: Bearer <user JWT>
//
// Returns { "url": "<signed url>", "expires_in": 60 } if the caller is an
// active user who owns the document (or is an admin).
//
// Ownership rules (see supabase/SCHEMA_ASSUMPTIONS.md):
//  - organizer-documents: a row in `organizer_documents` with this
//    `storage_path` must belong to an `organizer_profiles` row whose
//    `user_id` is the caller.
//  - booking-documents: objects live under `<booking_id>/...`. The caller must
//    be the booking's traveler, or the organizer who owns the booked trip.
//  - admins (user_profiles.role = 'admin') may read both buckets.
//
// SUPABASE_SERVICE_ROLE_KEY is injected by the Supabase platform into the
// Edge runtime only; it is never shipped to clients or committed to git.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.4";

const SIGNED_URL_TTL_SECONDS = 60;
const ALLOWED_BUCKETS = ["organizer-documents", "booking-documents"] as const;
type Bucket = (typeof ALLOWED_BUCKETS)[number];

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
      "Cache-Control": "no-store",
    },
  });
}

// deno-lint-ignore no-explicit-any
type Db = any;

async function ownsOrganizerDocument(
  admin: Db,
  userId: string,
  path: string,
): Promise<boolean> {
  const { data, error } = await admin
    .from("organizer_documents")
    .select("id, organizer_profiles!inner(user_id)")
    .eq("storage_path", path)
    .eq("organizer_profiles.user_id", userId)
    .limit(1);
  if (error) throw error;
  return (data?.length ?? 0) > 0;
}

async function ownsBookingDocument(
  admin: Db,
  userId: string,
  path: string,
): Promise<boolean> {
  const bookingId = path.split("/")[0];
  const uuid =
    /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  if (!uuid.test(bookingId)) return false;

  const { data, error } = await admin
    .from("bookings")
    .select("traveler_id, trips!inner(organizer_id, organizer_profiles!inner(user_id))")
    .eq("id", bookingId)
    .maybeSingle();
  if (error) throw error;
  if (!data) return false;
  const organizerUserId = data.trips?.organizer_profiles?.user_id;
  return data.traveler_id === userId || organizerUserId === userId;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceKey) {
    console.error("Edge function environment is not configured");
    return json({ error: "server_misconfigured" }, 500);
  }

  // 1. Verify the caller's JWT against Supabase Auth.
  const authHeader = req.headers.get("Authorization") ?? "";
  const token = authHeader.replace(/^Bearer\s+/i, "").trim();
  if (!token) return json({ error: "missing_token" }, 401);

  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser(token);
  if (userError || !userData?.user) return json({ error: "invalid_token" }, 401);
  const userId = userData.user.id;

  // 2. Validate input.
  let body: { bucket?: string; path?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }
  const bucket = body.bucket as Bucket;
  const path = (body.path ?? "").trim();
  if (!ALLOWED_BUCKETS.includes(bucket)) return json({ error: "invalid_bucket" }, 400);
  if (
    !path || path.length > 512 || path.startsWith("/") ||
    path.split("/").some((seg) => seg === ".." || seg === "")
  ) {
    return json({ error: "invalid_path" }, 400);
  }

  const admin: Db = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  try {
    // 3. Caller must have an active account.
    const { data: profile, error: profileError } = await admin
      .from("user_profiles")
      .select("role, status")
      .eq("id", userId)
      .maybeSingle();
    if (profileError) throw profileError;
    if (!profile || profile.status !== "active") {
      return json({ error: "account_not_active" }, 403);
    }

    // 4. Authorise: admin, or owner of the document.
    const isAdmin = profile.role === "admin";
    const allowed = isAdmin ||
      (bucket === "organizer-documents"
        ? await ownsOrganizerDocument(admin, userId, path)
        : await ownsBookingDocument(admin, userId, path));
    if (!allowed) return json({ error: "forbidden" }, 403);

    // 5. Issue a short-lived signed URL.
    const { data: signed, error: signError } = await admin.storage
      .from(bucket)
      .createSignedUrl(path, SIGNED_URL_TTL_SECONDS);
    if (signError || !signed?.signedUrl) return json({ error: "not_found" }, 404);

    return json({ url: signed.signedUrl, expires_in: SIGNED_URL_TTL_SECONDS });
  } catch (e) {
    console.error("get-signed-doc-url failed", e);
    return json({ error: "internal_error" }, 500);
  }
});
