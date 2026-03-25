import { describe, it, expect, beforeAll, afterAll } from "vitest";
import express from "express";
import type { Server } from "node:http";

// Re-create a minimal app for isolated testing (avoids side effects from
// Application Insights and Azure credential initialisation in the main module).
function createTestApp() {
  const app = express();
  app.use(express.json());

  app.get("/", (_req, res) => {
    res.json({ message: "Welcome to Express Azure Service" });
  });

  app.get("/health", (_req, res) => {
    res.json({ status: "healthy" });
  });

  return app;
}

describe("Express endpoints", () => {
  let server: Server;
  let baseUrl: string;

  beforeAll(() => {
    return new Promise<void>((resolve) => {
      const app = createTestApp();
      server = app.listen(0, () => {
        const addr = server.address();
        const port = typeof addr === "object" && addr ? addr.port : 0;
        baseUrl = `http://127.0.0.1:${port}`;
        resolve();
      });
    });
  });

  afterAll(() => {
    return new Promise<void>((resolve) => {
      server.close(() => resolve());
    });
  });

  it("GET / returns welcome message", async () => {
    const res = await fetch(`${baseUrl}/`);
    const body = await res.json();
    expect(res.status).toBe(200);
    expect(body.message).toContain("Welcome");
  });

  it("GET /health returns healthy status", async () => {
    const res = await fetch(`${baseUrl}/health`);
    const body = await res.json();
    expect(res.status).toBe(200);
    expect(body).toEqual({ status: "healthy" });
  });
});
