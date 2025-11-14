using MongoDB.Driver;
using Microsoft.AspNetCore.SignalR;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Configure MongoDB
var mongoConnectionString = builder.Configuration.GetConnectionString("MongoDB") 
    ?? throw new InvalidOperationException("MongoDB connection string not found");
builder.Services.AddSingleton<IMongoClient>(new MongoClient(mongoConnectionString));

// Configure SignalR with Azure SignalR Service
var signalRConnectionString = builder.Configuration["Azure:SignalR:ConnectionString"];
if (!string.IsNullOrEmpty(signalRConnectionString))
{
    builder.Services.AddSignalR().AddAzureSignalR(signalRConnectionString);
}
else
{
    builder.Services.AddSignalR();
}

// Add Application Insights
builder.Services.AddApplicationInsightsTelemetry();

// Configure CORS
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.WithOrigins(
            builder.Configuration.GetSection("AllowedOrigins").Get<string[]>() ?? Array.Empty<string>()
        )
        .AllowAnyMethod()
        .AllowAnyHeader()
        .AllowCredentials();
    });
});

// Health checks
builder.Services.AddHealthChecks()
    .AddMongoDb(mongoConnectionString, name: "mongodb");

var app = builder.Build();

// Configure the HTTP request pipeline
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseCors();
app.UseAuthorization();

app.MapControllers();
app.MapHealthChecks("/health");

// Map SignalR hubs
app.MapHub<NotificationHub>("/hubs/notifications");

app.Run();

// SignalR Hub for real-time notifications
public class NotificationHub : Hub
{
    public async Task SendProductUpdate(string productId, object data)
    {
        await Clients.All.SendAsync("ProductUpdated", productId, data);
    }

    public async Task SendInventoryUpdate(string storeId, object data)
    {
        await Clients.All.SendAsync("InventoryUpdated", storeId, data);
    }
}
