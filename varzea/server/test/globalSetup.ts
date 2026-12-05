import "dotenv/config";
import { execSync } from "node:child_process";

export const testDatabaseUrl =
  process.env.TEST_DATABASE_URL ?? "postgresql://postgres:postgres@localhost:5432/varzea_test?schema=public";

export default function setup() {
  execSync("npx prisma db execute --schema prisma/schema.prisma --file ../database/ddl.sql", {
    env: { ...process.env, DATABASE_URL: testDatabaseUrl },
    stdio: "pipe",
  });
}
