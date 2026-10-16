import { createClient } from "npm:@supabase/supabase-js@2";

declare const Deno: {
  env: { get(name: string): string | undefined };
  serve(handler: (req: Request) => Response | Promise<Response>): void;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const pageSize = 500;
const idFilterBatchSize = 100;

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function requireEnvironment(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing ${name}`);
  return value;
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return jsonResponse({ error: "Authentication required" }, 401);
  }

  try {
    const admin = createClient(
      requireEnvironment("SUPABASE_URL"),
      requireEnvironment("SUPABASE_SERVICE_ROLE_KEY"),
      { auth: { autoRefreshToken: false, persistSession: false } },
    );
    const { data: userResult, error: userError } = await admin.auth.getUser(
      authorization.slice("Bearer ".length),
    );
    if (userError || !userResult.user) {
      return jsonResponse({ error: "Invalid session" }, 401);
    }

    const user = userResult.user;
    const profile = await fetchRows(
      admin,
      "profiles",
      (query) => query.eq("id", user.id),
    );
    const [
      tasks,
      courses,
      taskSources,
      reminders,
      memberships,
      ownedSpaces,
      receipts,
      feedback,
    ] = await Promise.all([
      fetchRows(admin, "tasks", (query) => query.eq("user_id", user.id)),
      fetchRows(admin, "courses", (query) => query.eq("user_id", user.id)),
      fetchRows(admin, "task_sources", (query) => query.eq("user_id", user.id)),
      fetchRows(admin, "reminders", (query) => query.eq("user_id", user.id)),
      fetchRows(
        admin,
        "space_members",
        (query) => query.eq("user_id", user.id),
      ),
      fetchRows(
        admin,
        "spaces",
        (query) => query.eq("owner_id", user.id).is("deleted_at", null),
      ),
      fetchRows(
        admin,
        "shared_task_receipts",
        (query) => query.eq("user_id", user.id),
      ),
      fetchRows(
        admin,
        "support_feedback",
        (query) => query.eq("user_id", user.id),
      ),
    ]);

    const candidateSpaceIds = uniqueStrings([
      ...memberships
        .filter((row) => row.status === "active")
        .map((row) => row.space_id),
      ...ownedSpaces.map((row) => row.id),
    ]);
    const memberSpaces = candidateSpaceIds.length === 0 ? [] : await fetchRows(
      admin,
      "spaces",
      (query) => query.in("id", candidateSpaceIds).is("deleted_at", null),
    );
    const accessibleSpaceIds = uniqueStrings(memberSpaces.map((row) => row.id));
    const [sharedTasks, templates] = accessibleSpaceIds.length === 0
      ? [[], []]
      : await Promise.all([
        fetchRowsByIds(admin, "shared_tasks", "space_id", accessibleSpaceIds),
        fetchRowsByIds(
          admin,
          "space_task_templates",
          "space_id",
          accessibleSpaceIds,
        ),
      ]);
    const allSpaces = mergeById([...ownedSpaces, ...memberSpaces]);
    const sharedTaskIds = uniqueStrings(sharedTasks.map((row) => row.id));
    const updateEvents = sharedTaskIds.length === 0 ? [] : await fetchRowsByIds(
      admin,
      "shared_task_update_events",
      "shared_task_id",
      sharedTaskIds,
    );

    return jsonResponse({
      format: "allflow-account-data",
      version: 1,
      exported_at: new Date().toISOString(),
      account: {
        id: user.id,
        email: user.email ?? null,
        created_at: user.created_at,
        profile: profile[0] ?? null,
      },
      data: {
        tasks,
        courses,
        task_sources: taskSources,
        reminders,
        spaces: allSpaces,
        memberships,
        shared_tasks: sharedTasks,
        shared_task_receipts: receipts,
        shared_task_update_events: updateEvents,
        space_task_templates: templates,
        support_feedback: feedback,
      },
    });
  } catch (error) {
    console.error("Account data export failed", error);
    return jsonResponse({ error: "Account data export failed" }, 500);
  }
});

function uniqueStrings(values: unknown[]): string[] {
  return [
    ...new Set(
      values.filter((value): value is string =>
        typeof value === "string" && value.length > 0
      ),
    ),
  ];
}

function mergeById(rows: Record<string, unknown>[]) {
  return [...new Map(rows.map((row) => [row.id, row])).values()];
}

async function fetchRows(
  client: any,
  table: string,
  filter: (query: any) => any,
): Promise<Record<string, any>[]> {
  const rows: Record<string, any>[] = [];
  for (let start = 0;; start += pageSize) {
    const { data, error } = await filter(client.from(table).select("*"))
      .range(start, start + pageSize - 1);
    if (error) throw error;
    const page = (data ?? []) as Record<string, any>[];
    rows.push(...page);
    if (page.length < pageSize) return rows;
  }
}

async function fetchRowsByIds(
  client: any,
  table: string,
  column: string,
  ids: string[],
): Promise<Record<string, any>[]> {
  const rows: Record<string, any>[] = [];
  for (let start = 0; start < ids.length; start += idFilterBatchSize) {
    const batch = ids.slice(start, start + idFilterBatchSize);
    rows.push(
      ...await fetchRows(
        client,
        table,
        (query) => query.in(column, batch),
      ),
    );
  }
  return rows;
}
