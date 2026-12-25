// Contact API for ${project.appName}. Run with: dotnet run
using System.Text.Json;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.UseUrls(Environment.GetEnvironmentVariable("ASPNETCORE_URLS") ?? "http://localhost:8080");
builder.Services.AddDbContext<MessageDb>(options => options.UseSqlite("Data Source=messages.db"));
builder.Services.AddCors(options => options.AddDefaultPolicy(policy => policy.WithOrigins("http://localhost:5173").AllowAnyHeader().AllowAnyMethod()));
var app = builder.Build();
app.UseCors();
using (var scope = app.Services.CreateScope()) scope.ServiceProvider.GetRequiredService<MessageDb>().Database.EnsureCreated();

app.MapPost("/api/messages", async (Dictionary<string, JsonElement> input, MessageDb db) =>
{
    if (input.Count == 0) return Results.BadRequest(new { error = "Message is empty" });
    if (input.Values.Any(value => value.ValueKind == JsonValueKind.String && (value.GetString()?.Length ?? 0) > 5000))
        return Results.BadRequest(new { error = "Field is too long" });
    if (input.TryGetValue("email", out var email) && email.ValueKind == JsonValueKind.String &&
        !string.IsNullOrWhiteSpace(email.GetString()) &&
        !System.Text.RegularExpressions.Regex.IsMatch(email.GetString()!, @"^[^\s@]+@[^\s@]+\.[^\s@]+$"))
        return Results.BadRequest(new { error = "Invalid email" });
    var message = new Message { Payload = JsonSerializer.Serialize(input) };
    db.Messages.Add(message);
    await db.SaveChangesAsync();
    return Results.Created("/api/messages/" + message.Id, View(message));
});
app.MapGet("/api/messages", async (MessageDb db) => (await db.Messages.ToListAsync()).Select(View).ToList());
app.Run();

static Dictionary<string, object?> View(Message message)
{
    var result = new Dictionary<string, object?> { ["id"] = message.Id };
    foreach (var field in JsonSerializer.Deserialize<Dictionary<string, JsonElement>>(message.Payload)!) result[field.Key] = field.Value;
    return result;
}

public class Message
{
    public long Id { get; set; }
    public string Payload { get; set; } = "{}";
}

public class MessageDb(DbContextOptions<MessageDb> options) : DbContext(options)
{
    public DbSet<Message> Messages => Set<Message>();
}
