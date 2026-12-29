const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Cache-Control": "no-store",
  "Content-Type": "application/json",
};

const origin = "https://studentportal.universitysolutions.in";
const cookiePattern = /^PHPSESSID=[A-Za-z0-9,-]+$/;
const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), { headers, status });
const present = (value: unknown) => typeof value === "string" && value.trim().length > 0;

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") return new Response(null, { headers });
  if (request.method !== "POST") return json({ error: "POST required" }, 405);
  const input = await request.json().catch(() => null);
  if (!input || typeof input.action !== "string") return json({ error: "Invalid request" }, 400);
  const { action, cookie, regno, password, captcha, examNo, registrationNumber, degree } = input;
  const options: RequestInit = { redirect: "manual", signal: AbortSignal.timeout(25000) };
  if (action !== "captcha") {
    if (typeof cookie !== "string" || !cookiePattern.test(cookie)) {
      return json({ status: 401, body: "", contentType: "text/plain" });
    }
    options.headers = { Cookie: cookie };
  }
  let path: string;
  switch (action) {
    case "captcha":
      path = "/get_captcha.php";
      options.headers = { "Cache-Control": "no-cache" };
      break;
    case "login":
      if (![regno, password, captcha].every(present)) return json({ error: "Missing login fields" }, 400);
      path = "/signin.php";
      options.method = "POST";
      options.body = new URLSearchParams({ regno, passwd: password, captcha });
      break;
    case "profile":
      path = "/src/profile.php";
      break;
    case "attendance":
      path = "/app.php?a=viewAttendanceDetsummary&univcode=049";
      break;
    case "ia-marks":
      path = "/app.php?a=viewIaMarksNew&univcode=049";
      break;
    case "results":
      path = "/src/results_new.php?a=getResAll&_=" + Date.now();
      break;
    case "result-detail":
      if (![examNo, registrationNumber, degree].every(present)) return json({ error: "Missing exam fields" }, 400);
      path = "/src/results_new.php?" + new URLSearchParams({
        a: "getResults", examno: examNo, regno: registrationNumber, degree,
      });
      break;
    default:
      return json({ error: "Unsupported action" }, 400);
  }
  try {
    const response = await fetch(origin + path, options);
    const session = response.headers.getSetCookie()
      .map((value) => value.split(";")[0].trim())
      .find((value) => cookiePattern.test(value));
    let body: string;
    if (action === "captcha") {
      const bytes = new Uint8Array(await response.arrayBuffer());
      let binary = "";
      for (const byte of bytes) binary += String.fromCharCode(byte);
      body = btoa(binary);
    } else {
      body = await response.text();
    }
    return json({
      body, cookie: session, status: response.status,
      contentType: response.headers.get("content-type") || "text/plain",
    });
  } catch {
    return json({ error: "Portal unavailable" }, 502);
  }
});
