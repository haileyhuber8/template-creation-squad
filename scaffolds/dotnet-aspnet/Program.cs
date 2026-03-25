using Azure.Identity;
using Azure.AI.OpenAI;
using Microsoft.ApplicationInsights.Extensibility;
using OpenAI.Chat;

var builder = WebApplication.CreateBuilder(args);

// ---------------------------------------------------------------------------
// Application Insights
// ---------------------------------------------------------------------------
builder.Services.AddApplicationInsightsTelemetry();

// ---------------------------------------------------------------------------
// Health checks
// ---------------------------------------------------------------------------
builder.Services.AddHealthChecks();

// ---------------------------------------------------------------------------
// Azure credential (shared singleton)
// ---------------------------------------------------------------------------
var credential = new DefaultAzureCredential();
builder.Services.AddSingleton(credential);

// ---------------------------------------------------------------------------
// Optional: Azure OpenAI client
// ---------------------------------------------------------------------------
var useAiServices = string.Equals(
    builder.Configuration["USE_AI_SERVICES"], "true", StringComparison.OrdinalIgnoreCase);

if (useAiServices)
{
    var endpoint = builder.Configuration["AZURE_OPENAI_ENDPOINT"] ?? "";
    var client = new AzureOpenAIClient(new Uri(endpoint), credential);
    builder.Services.AddSingleton(client);
}

var app = builder.Build();

// ---------------------------------------------------------------------------
// Endpoints
// ---------------------------------------------------------------------------
app.MapGet("/", () => Results.Ok(new { message = "Welcome to ASP.NET Core Azure Service" }));

app.MapHealthChecks("/health");

if (useAiServices)
{
    app.MapPost("/ai/chat", async (ChatRequest request, AzureOpenAIClient aiClient, IConfiguration config) =>
    {
        if (string.IsNullOrWhiteSpace(request.Prompt))
        {
            return Results.BadRequest(new { error = "prompt is required" });
        }

        var deployment = config["AZURE_OPENAI_DEPLOYMENT"] ?? "gpt-4o";

        try
        {
            var chatClient = aiClient.GetChatClient(deployment);
            var completion = await chatClient.CompleteChatAsync(
                new List<ChatMessage> { new UserChatMessage(request.Prompt) });

            return Results.Ok(new { response = completion.Value.Content[0].Text });
        }
        catch (Exception ex)
        {
            return Results.Problem(detail: ex.Message, statusCode: 500);
        }
    });
}

app.Run();

// ---------------------------------------------------------------------------
// Request model
// ---------------------------------------------------------------------------
public record ChatRequest(string Prompt);
