@echo on
set source="E:\Adeeb\SvnRoot\WebtransMigration\05-SqlScripts"
set target=%1\SqlFiles\
for /f "tokens=*" %%a in ('dir %source%\*.sql /b /s') do (
  copy "%%a" %target%
)

