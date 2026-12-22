// Sends a change to the user's other devices by push (Firebase Cloud
// Messaging), so a phone with the app closed or asleep follows it at once
// (ADR 0007).
//
// Called by the app after it uploads a change:
//   POST { device: "<sender device id>", plan: { changedAt, ongoing, next } }
// with the user's session (Authorization header).
//
// Secret: FCM_SERVICE_ACCOUNT, the JSON key of a Firebase service account
// (Firebase console > Project settings > Service accounts).

import { createClient } from "npm:@supabase/supabase-js@2";
import { importPKCS8, SignJWT } from "npm:jose@5";

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

let cachedToken: { value: string; expiresAt: number } | null = null;

/** A Google OAuth access token for FCM, cached until shortly before expiry. */
async function accessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (cachedToken && cachedToken.expiresAt > now + 60) return cachedToken.value;
  const key = await importPKCS8(sa.private_key, "RS256");
  const assertion = await new SignJWT({
    scope: "https://www.googleapis.com/auth/firebase.messaging",
  })
    .setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(sa.client_email)
    .setSubject(sa.client_email)
    .setAudience("https://oauth2.googleapis.com/token")
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(key);
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  const body = await res.json();
  if (!res.ok) throw new Error(`OAuth: ${JSON.stringify(body)}`);
  cachedToken = { value: body.access_token, expiresAt: now + body.expires_in };
  return cachedToken.value;
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const auth = req.headers.get("Authorization");
  if (!auth) return json({ error: "Not signed in" }, 401);

  const rawAccount = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!rawAccount) return json({ error: "FCM_SERVICE_ACCOUNT not set" }, 500);
  const sa = JSON.parse(rawAccount) as ServiceAccount;

  // Acts as the signed-in user: row level security limits the tokens to
  // the user's own devices.
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY") ??
      Deno.env.get("SUPABASE_PUBLISHABLE_KEY")!,
    { global: { headers: { Authorization: auth } } },
  );
  const { data: userData } = await supabase.auth.getUser(
    auth.replace(/^Bearer /, ""),
  );
  if (!userData.user) return json({ error: "Not signed in" }, 401);

  // At most 30 calls per minute and account (allow_notify in the limits
  // migration), so one account cannot spend the project's push quota.
  const { data: allowed, error: limitError } = await supabase.rpc(
    "allow_notify",
  );
  if (limitError) return json({ error: limitError.message }, 500);
  if (allowed !== true) return json({ error: "Too many requests" }, 429);

  const { device, plan } = await req.json();
  if (typeof device !== "string" || typeof plan !== "object") {
    return json({ error: "Expected { device, plan }" }, 400);
  }

  const { data: tokens, error } = await supabase
    .from("push_tokens")
    .select("device_id, token")
    .neq("device_id", device)
    // An account has at most 10 (limit_push_tokens).
    .limit(10);
  if (error) return json({ error: error.message }, 500);
  if (!tokens?.length) return json({ sent: 0 });

  const bearer = await accessToken(sa);
  // The sender's account, from the verified session: a device follows only
  // pushes of the account signed in there (BreakPush.kt).
  const data = { plan: JSON.stringify(plan), sender: userData.user.id };
  let sent = 0;
  for (const { device_id, token } of tokens) {
    const res = await fetch(
      `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
      {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${bearer}`,
          "Content-Type": "application/json",
        },
        // High priority data message: Android wakes the app even in Doze.
        body: JSON.stringify({
          message: { token, data, android: { priority: "HIGH", ttl: "600s" } },
        }),
      },
    );
    if (res.ok) {
      sent++;
    } else if (res.status === 404 || res.status === 400) {
      // The app was uninstalled or the token is stale.
      const body = await res.text();
      if (body.includes("UNREGISTERED") || body.includes("INVALID_ARGUMENT")) {
        await supabase.from("push_tokens").delete().eq("device_id", device_id);
      }
    }
  }
  return json({ sent });
});
