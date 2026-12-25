// ASP.NET Core REST API for ${project.appName}. Run with: dotnet run
using System.ComponentModel.DataAnnotations;
using GeneratedApp.Models;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.UseUrls(Environment.GetEnvironmentVariable("ASPNETCORE_URLS") ?? "http://localhost:8080");
builder.Services.AddDbContext<AppDb>(options => options.UseSqlite("Data Source=app.db"));
builder.Services.AddCors(options => options.AddDefaultPolicy(policy => policy.WithOrigins("http://localhost:5173").AllowAnyHeader().AllowAnyMethod()));
var app = builder.Build();
app.UseCors();
using (var scope = app.Services.CreateScope()) scope.ServiceProvider.GetRequiredService<AppDb>().Database.EnsureCreated();

<#list project.sections as section>
// ${section.label} uses the same REST routes and JSON shape as the Java target.
app.MapGet("${section.apiPath}", async (AppDb db) => await db.Set<${section.pascalName}>().ToListAsync());
app.MapGet("${section.apiPath}/{id:long}", async (long id, AppDb db) =>
    await db.Set<${section.pascalName}>().FindAsync(id) is ${section.pascalName} item ? Results.Ok(item) : Results.NotFound());
app.MapPost("${section.apiPath}", async (${section.pascalName} input, AppDb db) =>
{
    var errors = Validate(input);
    if (errors.Count > 0) return Results.ValidationProblem(errors);
    input.Id = 0;
    db.Set<${section.pascalName}>().Add(input);
    await db.SaveChangesAsync();
    return Results.Created("${section.apiPath}/" + input.Id, input);
});
app.MapPut("${section.apiPath}/{id:long}", async (long id, ${section.pascalName} input, AppDb db) =>
{
    var errors = Validate(input);
    if (errors.Count > 0) return Results.ValidationProblem(errors);
    var current = await db.Set<${section.pascalName}>().FindAsync(id);
    if (current is null) return Results.NotFound();
<#list section.fields as f>
    current.${f.pascalName} = input.${f.pascalName};
</#list>
    await db.SaveChangesAsync();
    return Results.Ok(current);
});
app.MapDelete("${section.apiPath}/{id:long}", async (long id, AppDb db) =>
{
    var current = await db.Set<${section.pascalName}>().FindAsync(id);
    if (current is null) return Results.NotFound();
    db.Remove(current);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

</#list>
app.Run();

static Dictionary<string, string[]> Validate<T>(T input)
{
    var results = new List<ValidationResult>();
    Validator.TryValidateObject(input!, new ValidationContext(input!), results, true);
    return results.GroupBy(result => result.MemberNames.FirstOrDefault() ?? "record")
        .ToDictionary(group => group.Key, group => group.Select(result => result.ErrorMessage ?? "Invalid value").ToArray());
}

public class AppDb(DbContextOptions<AppDb> options) : DbContext(options)
{
<#list project.sections as section>
    public DbSet<${section.pascalName}> ${section.pluralPascalName} => Set<${section.pascalName}>();
</#list>
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
<#list project.sections as section>
<#list section.fields as f>
<#if f.unique>
        modelBuilder.Entity<${section.pascalName}>().HasIndex(item => item.${f.pascalName}).IsUnique();
</#if>
</#list>
</#list>
    }
}
