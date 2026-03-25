import express, { Request, Response } from "express";
import { DefaultAzureCredential, getBearerTokenProvider } from "@azure/identity";
import { useAzureMonitor } from "@azure/monitor-opentelemetry";
import "dotenv/config";

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------
const PORT = parseInt(process.env.PORT ?? "3000", 10);
const APP_NAME = process.env.APP_NAME ?? "Express Azure Service";
const USE_AI_SERVICES = process.env.USE_AI_SERVICES?.toLowerCase() === "true";
const AZURE_OPENAI_ENDPOINT = process.env.AZURE_OPENAI_ENDPOINT ?? "";
const AZURE_OPENAI_DEPLOYMENT = process.env.AZURE_OPENAI_DEPLOYMENT ?? "gpt-4o";
const AZURE_OPENAI_API_VERSION = process.env.AZURE_OPENAI_API_VERSION ?? "2024-06-01";

// ---------------------------------------------------------------------------
// Application Insights (enabled when connection string is present)
// ---------------------------------------------------------------------------
if (process.env.APPLICATIONINSIGHTS_CONNECTION_STRING) {
  useAzureMonitor({
    azureMonitorExporterOptions: {
      connectionString: process.env.APPLICATIONINSIGHTS_CONNECTION_STRING,
    },
  });
}

// ---------------------------------------------------------------------------
// Azure credential (shared instance)
// ---------------------------------------------------------------------------
const credential = new DefaultAzureCredential();

// ---------------------------------------------------------------------------
// Express application
// ---------------------------------------------------------------------------
const app = express();
app.use(express.json());

app.get("/", (_req: Request, res: Response) => {
  res.json({ message: `Welcome to ${APP_NAME}` });
});

app.get("/health", (_req: Request, res: Response) => {
  res.json({ status: "healthy" });
});

// ---------------------------------------------------------------------------
// Optional AI endpoint -- enabled only when USE_AI_SERVICES is set
// ---------------------------------------------------------------------------
if (USE_AI_SERVICES) {
  // Dynamic import keeps the dependency optional at runtime
  import("@azure/openai").then(({ AzureOpenAI }) => {
    const tokenProvider = getBearerTokenProvider(
      credential,
      "https://cognitiveservices.azure.com/.default",
    );

    const aiClient = new AzureOpenAI({
      endpoint: AZURE_OPENAI_ENDPOINT,
      azureADTokenProvider: tokenProvider,
      apiVersion: AZURE_OPENAI_API_VERSION,
    });

    app.post("/ai/chat", async (req: Request, res: Response) => {
      const { prompt } = req.body as { prompt?: string };
      if (!prompt) {
        res.status(400).json({ error: "prompt is required" });
        return;
      }

      try {
        const completion = await aiClient.chat.completions.create({
          model: AZURE_OPENAI_DEPLOYMENT,
          messages: [{ role: "user", content: prompt }],
        });
        res.json({ response: completion.choices[0]?.message?.content ?? "" });
      } catch (err) {
        console.error("Azure OpenAI call failed", err);
        res.status(500).json({ error: String(err) });
      }
    });
  });
}

// ---------------------------------------------------------------------------
// Start server
// ---------------------------------------------------------------------------
app.listen(PORT, () => {
  console.log(`${APP_NAME} listening on port ${PORT}`);
});

export default app;
