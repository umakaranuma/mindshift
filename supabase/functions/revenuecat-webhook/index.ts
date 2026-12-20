// Supabase Edge Function: RevenueCat -> public.subscriptions
// Deploy:  supabase functions deploy revenuecat-webhook --no-verify-jwt
// Secret:  supabase secrets set RC_WEBHOOK_SECRET=<long random string>
// In RevenueCat (Project settings > Integrations > Webhooks) set:
//   URL: https://<project-ref>.supabase.co/functions/v1/revenuecat-webhook
//   Authorization header: Bearer <the same long random string>
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are injected by Supabase automatically
// and exist only inside the function (never in the Flutter app).
import { createClient } from "npm:@supabase/supabase-js@2";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("method not allowed", { status: 405 });
  if (req.headers.get("authorization") !== `Bearer ${Deno.env.get("RC_WEBHOOK_SECRET")}`) {
    return new Response("unauthorized", { status: 401 });
  }

  const { event } = await req.json();
  const uid: string | undefined = event?.app_user_id;
  // The app calls Purchases.logIn(<supabase user id>). Anonymous ids are ignored.
  if (!uid || !UUID.test(uid)) return new Response("ignored", { status: 200 });

  const expiresMs: number | null = event.expiration_at_ms ?? null;
  const expires = expiresMs ? new Date(expiresMs).toISOString() : null;
  const live = !expiresMs || expiresMs > Date.now();
  const isTrial = event.period_type === "TRIAL";

  let status: string;
  switch (event.type) {
    case "INITIAL_PURCHASE":
    case "RENEWAL":
    case "UNCANCELLATION":
    case "PRODUCT_CHANGE":
    case "NON_RENEWING_PURCHASE":
      status = isTrial ? "trialing" : "active";
      break;
    case "CANCELLATION":        // auto-renew turned off; access continues until expiry
      status = live ? (isTrial ? "trialing" : "cancelled") : "expired";
      break;
    case "BILLING_ISSUE":
      status = "grace";
      break;
    case "EXPIRATION":
      status = "expired";
      break;
    default:
      return new Response("ignored", { status: 200 });
  }

  const entitled = ["trialing", "active", "grace", "cancelled"].includes(status) && live;

  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
  const { error } = await db.from("subscriptions").upsert({
    user_id: uid,
    entitlement: entitled ? "pro" : "free",
    status,
    product_id: event.product_id ?? null,
    store: event.store === "PLAY_STORE" ? "play_store"
      : event.store === "APP_STORE" ? "app_store" : "promotional",
    trial_ends_at: isTrial ? expires : null,
    current_period_end: expires,
    revenuecat_id: event.original_app_user_id ?? uid,
    updated_at: new Date().toISOString(),
  });
  if (error) return new Response(error.message, { status: 500 });
  return new Response("ok", { status: 200 });
});
