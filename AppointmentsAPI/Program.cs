using AppointmentsAPI.Data;
using AppointmentsAPI.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.Extensions.FileProviders;
using Microsoft.IdentityModel.Tokens;
using System.Text;


var builder = WebApplication.CreateBuilder(args);



// ============================
// DATABASE
// ============================
builder.Services.AddSingleton<Database>();

// ============================
// KESTREL – CHỈ DÙNG HTTP
// ============================
builder.WebHost.ConfigureKestrel(options =>
{
    options.ListenAnyIP(5000);           // Cho Flutter
    options.ListenAnyIP(7143);           // Cho Swagger
    options.ListenAnyIP(7134);           // Cho RadminVPN
});

// ============================
// CORS – AllowAll
// ============================
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll",
        policy => policy
            .AllowAnyOrigin()
            .AllowAnyHeader()
            .AllowAnyMethod());
});

// ============================
// JWT AUTH
// ============================
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
.AddJwtBearer(options =>
{
    var key = Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"] ?? "MySuperSecretKey123456789");

    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = false,
        ValidateAudience = false,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(key)
    };
});


// ============================
// CONTROLLERS + SWAGGER
// ============================
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddSingleton<EmailService>();
builder.Services.AddScoped<AppointmentsAPI.Services.EmailService>();

var app = builder.Build();

// ============================
// MIDDLEWARE PIPELINE
// ============================
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// ❌ Không dùng HTTPS redirect
// app.UseHttpsRedirection();

app.UseCors("AllowAll");

app.UseAuthentication();
app.UseAuthorization();


// ============================
// SERVE STATIC FILES (wwwroot/result-images)
// ============================
app.UseStaticFiles();

var resultImagesPath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "result-images");

if (!Directory.Exists(resultImagesPath))
{
    Directory.CreateDirectory(resultImagesPath);
}

app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(resultImagesPath),
    RequestPath = "/result-images"
});

// ============================
// SERVE STATIC FILES (wwwroot/uploads/avatars)
// ============================
var avatarPath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "uploads", "avatars");

if (!Directory.Exists(avatarPath))
{
    Directory.CreateDirectory(avatarPath);
}

app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new PhysicalFileProvider(avatarPath),
    RequestPath = "/uploads/avatars"
});



app.MapControllers();

app.Run();
