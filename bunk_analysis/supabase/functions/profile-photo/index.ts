const corsHeaders = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const photoBaseUrl =
    "https://university-student-photos.s3.ap-south-1.amazonaws.com/049/student_photos";

Deno.serve(async (request) => {
    if (request.method === "OPTIONS") {
        return new Response("ok", { headers: corsHeaders });
    }

    if (request.method !== "GET") {
        return new Response("Method not allowed", {
            status: 405,
            headers: corsHeaders,
        });
    }

    const usn = new URL(request.url).searchParams.get("usn")?.trim() ?? "";
    if (!/^[A-Za-z0-9]+$/.test(usn)) {
        return new Response("Invalid student identifier", {
            status: 400,
            headers: corsHeaders,
        });
    }

    const upstream = await fetch(`${photoBaseUrl}/${usn}.JPG`);
    if (!upstream.ok || !upstream.body) {
        return new Response("Photo not found", {
            status: upstream.status === 404 ? 404 : 502,
            headers: corsHeaders,
        });
    }

    return new Response(upstream.body, {
        status: 200,
        headers: {
            ...corsHeaders,
            "Content-Type": upstream.headers.get("content-type") ?? "image/jpeg",
            "Cache-Control": "public, max-age=3600",
        },
    });
});
