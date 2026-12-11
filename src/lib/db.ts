import { Pool, type PoolClient, type QueryResultRow } from "pg";

// Self-hosted Postgres over the container network. Schema changes live in
// db/schema.sql and are applied with `npm run db:migrate`, never at request time.
//
// This replaces @neondatabase/serverless. That driver spoke HTTP to Neon's SQL
// endpoint and returned rows directly; `pg` speaks the Postgres wire protocol and
// returns a result object. The shim below keeps the old call shapes intact, so the
// existing db()`...` call sites and every transaction() form work unchanged:
//
//   await db()`SELECT ...`                      -> Row[]
//   await db().transaction([q1, q2])            -> Row[][]
//   await db().transaction((sql) => [q1, q2])   -> Row[][]

export type Row = QueryResultRow;

const databaseUrl = process.env.DATABASE_URL;

// Retry brief network failures (container restarts, DNS hiccups). Only errors
// raised while *connecting* are retried - the statement never reached Postgres,
// so a retry cannot apply a write twice.
const RETRYABLE = new Set([
  "ETIMEDOUT",
  "ECONNREFUSED",
  "ENOTFOUND",
  "EAI_AGAIN",
  "ENETUNREACH",
  "EHOSTUNREACH",
]);
const DELAYS_MS = [200, 600, 1500];

const pool = databaseUrl
  ? new Pool({
      connectionString: databaseUrl,
      max: Number(process.env.PGPOOL_MAX ?? 10),
      idleTimeoutMillis: 30_000,
      connectionTimeoutMillis: 10_000,
      // Managed Postgres (Neon/RDS) needs TLS; the local container does not.
      ...(process.env.PGSSL === "require" ? { ssl: { rejectUnauthorized: false } } : {}),
    })
  : null;

// An idle-client error with no listener attached would crash the process.
pool?.on("error", (err) => console.error("pg pool error:", err.message));

function isRetryable(err: unknown) {
  const code = (err as { code?: string })?.code;
  return typeof code === "string" && RETRYABLE.has(code);
}

/** A statement built but deliberately not yet run, so transaction() can collect several. */
type Pending = { text: string; values: unknown[] };
const PENDING = Symbol("pending-sql");

export type SqlQuery<T extends Row = Row> = PromiseLike<T[]> & {
  readonly [PENDING]: Pending;
};

/** Turn a tagged template into parameterised SQL. Values are never interpolated. */
function build(strings: TemplateStringsArray, values: unknown[]): Pending {
  let text = "";
  for (let i = 0; i < strings.length; i += 1) {
    text += strings[i];
    if (i < values.length) text += `$${i + 1}`;
  }
  return { text, values };
}

function poolOrThrow(): Pool {
  if (!pool) throw new Error("DATABASE_URL is not configured");
  return pool;
}

async function runOnPool(p: Pending): Promise<Row[]> {
  for (let attempt = 0; ; attempt += 1) {
    try {
      const res = await poolOrThrow().query(p.text, p.values);
      return res.rows;
    } catch (err) {
      if (attempt >= DELAYS_MS.length || !isRetryable(err)) throw err;
      const code = (err as { code?: string }).code;
      console.warn(`Postgres connection ${code}; retrying (${attempt + 1}/${DELAYS_MS.length})`);
      await new Promise((r) => setTimeout(r, DELAYS_MS[attempt]));
    }
  }
}

/**
 * Lazy, single-shot query. It only touches the database when awaited, which is
 * what lets transaction() receive un-run queries and replay them on one client.
 */
function lazyQuery(pending: Pending): SqlQuery {
  let started: Promise<Row[]> | undefined;
  const start = () => (started ??= runOnPool(pending));
  return {
    [PENDING]: pending,
    then: (onOk, onErr) => start().then(onOk, onErr),
  } as SqlQuery;
}

type SqlTag = <T extends Row = Row>(
  strings: TemplateStringsArray,
  ...values: unknown[]
) => SqlQuery<T>;

const tag = ((strings: TemplateStringsArray, ...values: unknown[]) =>
  lazyQuery(build(strings, values))) as SqlTag;

/** All statements commit together or none do. */
async function transaction(
  input: readonly SqlQuery[] | ((sql: SqlTag) => readonly SqlQuery[]),
): Promise<Row[][]> {
  const queries = typeof input === "function" ? input(tag) : input;
  const client: PoolClient = await poolOrThrow().connect();
  try {
    await client.query("BEGIN");
    const results: Row[][] = [];
    for (const q of queries) {
      const pending = (q as { [PENDING]?: Pending })[PENDING];
      if (!pending) throw new Error("transaction() accepts only db()`...` queries");
      const res = await client.query(pending.text, pending.values);
      results.push(res.rows);
    }
    await client.query("COMMIT");
    return results;
  } catch (err) {
    await client.query("ROLLBACK").catch(() => {});
    throw err;
  } finally {
    client.release();
  }
}

export type Sql = SqlTag & { transaction: typeof transaction };

export const sql: Sql | null = databaseUrl
  ? (Object.assign(tag, { transaction }) as Sql)
  : null;

export function db(): Sql {
  if (!sql) throw new Error("DATABASE_URL is not configured");
  return sql;
}
