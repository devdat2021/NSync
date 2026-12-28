const corsHeaders = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Expose-Headers": "X-Portal-Cookie",
};

const portalOrigin = "https://studentportal.universitysolutions.in";

type ProxyRequest = {
    action?: "login" | "profile" | "attendance" | "results" | "result-detail";
    regno?: string;
    password?: string;
    cookie?: string;
    date?: string;
    examNo?: string;
    registrationNumber?: string;
};

function jsonHeaders() {
    return { ...corsHeaders, "Content-Type": "application/json" };
}

Deno.serve(async (request) => {
    if (request.method === "OPTIONS") {
        return new Response("ok", { headers: corsHeaders });
    }

    if (request.method !== "POST") {
        return new Response(JSON.stringify({ error: "POST is required" }), {
            status: 405,
            headers: jsonHeaders(),
        });
    }

    try {
        const body = (await request.json()) as ProxyRequest;
        let upstream: Response;

        switch (body.action) {
            case "login": {
                if (!body.regno || !body.password) {
                    return new Response(JSON.stringify({ error: "Credentials are required" }), {
                        status: 400,
                        headers: jsonHeaders(),
                    });
                }

                const form = new URLSearchParams({
                    regno: body.regno,
                    passwd: body.password,
                });
                upstream = await fetch(`${portalOrigin}/signin.php`, {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: form,
                });
                break;
            }
            case "profile": {
                if (!body.cookie) {
                    return new Response(JSON.stringify({ error: "Portal session is required" }), {
                        status: 401,
                        headers: jsonHeaders(),
                    });
                }
                upstream = await fetch(`${portalOrigin}/src/profile.php`, {
                    method: "POST",
                    headers: {
                        Cookie: body.cookie,
                        "Content-Type": "application/x-www-form-urlencoded",
                    },
                });
                break;
            }
            case "attendance": {
                if (!body.cookie || !body.date) {
                    return new Response(JSON.stringify({ error: "Portal session and date are required" }), {
                        status: 400,
                        headers: jsonHeaders(),
                    });
                }
                const query = new URLSearchParams({
                    a: "viewAttendanceDetsummary",
                    univcode: "049",
                    date: body.date,
                });
                upstream = await fetch(`${portalOrigin}/app.php?${query}`, {
                    headers: { Cookie: body.cookie },
                });
                break;
            }
            case "results": {
                if (!body.cookie || !body.registrationNumber) {
                    return new Response(JSON.stringify({ error: "Portal session and registration number are required" }), {
                        status: 400,
                        headers: jsonHeaders(),
                    });
                }
                const query = new URLSearchParams({
                    a: "getResAll",
                    UNIVCODE: "049",
                    REGNO: body.registrationNumber,
                });
                upstream = await fetch(`${portalOrigin}/src/results_new.php?${query}`, {
                    headers: { Cookie: body.cookie },
                });
                break;
            }
            case "result-detail": {
                if (!body.cookie || !body.examNo || !body.registrationNumber) {
                    return new Response(JSON.stringify({ error: "Portal session, exam number, and registration number are required" }), {
                        status: 400,
                        headers: jsonHeaders(),
                    });
                }
                const query = new URLSearchParams({
                    a: "getResDet",
                    examno: body.examNo,
                    regno: body.registrationNumber,
                });
                upstream = await fetch(`${portalOrigin}/src/results_new.php?${query}`, {
                    headers: { Cookie: body.cookie },
                });
                break;
            }
            default:
                return new Response(JSON.stringify({ error: "Unsupported portal action" }), {
                    status: 400,
                    headers: jsonHeaders(),
                });
        }

        const content = await upstream.text();
        const setCookie = upstream.headers.get("set-cookie");
        const cookie = setCookie?.split(",")[0].split(";")[0] ?? null;
        return new Response(JSON.stringify({ body: content, cookie }), {
            status: upstream.status,
            headers: jsonHeaders(),
        });
    } catch (error) {
        return new Response(JSON.stringify({ error: String(error) }), {
            status: 500,
            headers: jsonHeaders(),
        });
    }
});
