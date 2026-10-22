using LogisticsCoreAseet;

var oBuilder = WebApplication.CreateBuilder(args);

oBuilder.Services.AddControllers().AddJsonOptions(options =>
{
    options.JsonSerializerOptions.PropertyNamingPolicy = null;
});
oBuilder.Services.AddDistributedMemoryCache();
oBuilder.Services.AddEndpointsApiExplorer();
oBuilder.Services.AddSwaggerGen();

oBuilder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromSeconds(10);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

var oApp = oBuilder.Build();

// Configure the HTTP request pipeline.
if (oApp.Environment.IsDevelopment())
{
    oApp.UseSwagger();
    oApp.UseSwaggerUI();
}

oApp.UseHttpsRedirection();

oApp.UseAuthorization();

oApp.MapControllers();
oApp.UseStaticFiles();
 oApp.UseCors(x => x
            .AllowAnyOrigin()
            .AllowAnyMethod()
            .AllowAnyHeader());

ConfigurationManager oConfiguration = oBuilder.Configuration;
AppGlobalConfigData.initializeAppGlobalConfigurations(oApp.Environment.WebRootPath, oConfiguration);
oApp.UseSession();

oApp.Run();
