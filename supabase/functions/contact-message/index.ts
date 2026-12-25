import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://moochi.cz",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const ZOHO_ACCOUNT_ID = "1048137000000002001";
const BUSINESS_EMAIL = "hello@moochi.cz";

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function escapeHtml(value: string) {
  return value.replace(/[&<>"']/g, (char) => `&#${char.charCodeAt(0)};`);
}

function validEmail(value: string) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

async function sendContactEmail(supabase: any, name: string, email: string, subject: string, message: string) {
  const clientId = Deno.env.get("ZOHO_CLIENT_ID");
  const clientSecret = Deno.env.get("ZOHO_CLIENT_SECRET");
  if (!clientId || !clientSecret) throw new Error("Zoho OAuth configuration is missing.");

  const { data: integration, error } = await supabase
    .from("zoho_integration")
    .select("refresh_token")
    .eq("id", 1)
    .single();

  if (error || !integration?.refresh_token) throw new Error("Zoho refresh token is unavailable.");

  const tokenResponse = await fetch("https://accounts.zoho.eu/oauth/v2/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "refresh_token",
      client_id: clientId,
      client_secret: clientSecret,
      refresh_token: integration.refresh_token,
    }),
  });
  const tokenData = await tokenResponse.json();
  if (!tokenResponse.ok || !tokenData.access_token) {
    console.error("Zoho token error:", tokenData);
    throw new Error("Could not refresh Zoho access token.");
  }

  const safeName = escapeHtml(name);
  const safeEmail = escapeHtml(email);
  const safeSubject = escapeHtml(subject || "No subject provided");
  const safeMessage = escapeHtml(message).replace(/\r?\n/g, "<br>");
  const mailSubject = (subject || "New message").replace(/[\r\n]+/g, " ").slice(0, 160);
  const html = `<!DOCTYPE html><html lang="en"><body style="font-family:Arial,sans-serif;color:#543a34;line-height:1.6;">
    <h2 style="color:#c4476b;">New message from the MOOCHI website</h2>
    <p><b>Name:</b> ${safeName}</p>
    <p><b>Email:</b> <a href="mailto:${safeEmail}">${safeEmail}</a></p>
    <p><b>Subject:</b> ${safeSubject}</p>
    <hr style="border:0;border-top:1px solid #ead8d1;">
    <p>${safeMessage}</p>
  </body></html>`;

  const mailResponse = await fetch(`https://mail.zoho.eu/api/accounts/${ZOHO_ACCOUNT_ID}/messages`, {
    method: "POST",
    headers: {
      Authorization: `Zoho-oauthtoken ${tokenData.access_token}`,
      "Content-Type": "application/json",
      Accept: "application/json",
    },
    body: JSON.stringify({
      fromAddress: BUSINESS_EMAIL,
      toAddress: BUSINESS_EMAIL,
      subject: `[Website contact] ${mailSubject}`,
      content: html,
      mailFormat: "html",
      askReceipt: "no",
    }),
  });

  const result = await mailResponse.text();
  if (!mailResponse.ok) {
    console.error("Zoho contact email failed:", mailResponse.status, result);
    throw new Error("Zoho could not send the contact message.");
  }
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed." }, 405);

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !serviceKey) return json({ error: "Server configuration is incomplete." }, 500);

    const body = await req.json();
    if (!body || typeof body !== "object" || Array.isArray(body)) {
      return json({ error: "Invalid request body." }, 400);
    }

    // Hidden form field used as a basic bot honeypot.
    if (typeof body.website === "string" && body.website.trim()) {
      return json({ success: true, message: "Message received." });
    }

    const name = typeof body.name === "string" ? body.name.trim() : "";
    const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
    const subject = typeof body.subject === "string" ? body.subject.trim() : "";
    const message = typeof body.message === "string" ? body.message.trim() : "";

    if (!name || name.length > 120 || !validEmail(email) || email.length > 254) {
      return json({ error: "Please enter a valid name and email address." }, 400);
    }
    if (subject.length > 160 || !message || message.length > 5000) {
      return json({ error: "Please enter a message (up to 5,000 characters) and check the subject length." }, 400);
    }

    const supabase = createClient(supabaseUrl, serviceKey);
    await sendContactEmail(supabase, name, email, subject, message);
    return json({ success: true, message: "Your message has been sent to MOOCHI." });
  } catch (error) {
    console.error("Contact message error:", error);
    return json({ error: "We could not send your message right now. Please try again or email hello@moochi.cz." }, 502);
  }
});
