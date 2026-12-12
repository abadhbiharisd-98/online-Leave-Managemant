export default {
  async fetch(request, env) {
    if (request.method !== "POST") {
      return Response.json(
        { success: false, errors: [{ code: 405, message: "Method Not Allowed" }] },
        { status: 405 }
      );
    }

    const expectedToken = env.PROXY_SECRET || env.CF_API_TOKEN || "";
    const authHeader = request.headers.get("Authorization") || "";
    if (!expectedToken || authHeader !== `Bearer ${expectedToken}`) {
      return Response.json(
        { success: false, errors: [{ code: 401, message: "Unauthorized" }] },
        { status: 401 }
      );
    }

    try {
      const body = await request.json();
      const sql = (body && body.sql ? String(body.sql) : "").trim();
      if (!sql) {
        return Response.json(
          { success: false, errors: [{ code: 400, message: "Missing sql" }] },
          { status: 400 }
        );
      }

      const res = await env.DB.prepare(sql).all();
      return Response.json({
        success: true,
        result: [res],
        errors: [],
        messages: [],
      });
    } catch (err) {
      return Response.json(
        {
          success: false,
          errors: [{ code: 500, message: err && err.message ? err.message : String(err) }],
        },
        { status: 500 }
      );
    }
  },
};
