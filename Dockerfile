FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src
COPY 04-DevProjects-DLLs/ 04-DevProjects-DLLs/
COPY 04-DevProjects/LogisticsCoreApi/ 04-DevProjects/LogisticsCoreApi/
COPY 04-DevProjects/LogisticsUI/ 04-DevProjects/LogisticsUI/
RUN dotnet publish 04-DevProjects/LogisticsUI/LogisticsUI.csproj -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
COPY 03-Angular-Projects/webtrans-angular/dist/angular/ ./wwwroot/
ENV ASPNETCORE_URLS=http://0.0.0.0:10000
EXPOSE 10000
ENTRYPOINT ["dotnet", "LogisticsUI.dll"]
