echo off

cd .\%1\SqlFiles
if not exist "dbking.cfg" goto error1 
for /F "tokens=1,2 delims==" %%a in (dbking.cfg) do set %%a=%%b

if not exist "%2" goto error2 
if exist "SqlChanges.log" del SqlChanges.log

echo Started executing sql script on database '%sql_database%' on '%sql_server%' .. >> SqlChanges.log
echo *** >> SqlChanges.log  

for /F "delims=" %%a in (%2) do (
     echo ***executing SQL script %%a
     echo ***executing SQL script %%a >> SqlChanges.log
     
     echo set quoted_identifier on > tmp.sql
     echo: >> tmp.sql
     type %%a >> tmp.sql	  

     Sqlcmd -S %sql_server% -U %sql_user% -P "%sql_usr_password%" -d %sql_database% -i tmp.sql >> SqlChanges.log
)
goto done

:error1
echo dbking.cfg file not found in current folder %2
echo dbking.cfg file not found in current folder %2 >> SqlChanges.log
goto done

:error2
echo "%2" file not found in SQL files folder >> SqlChanges.log

:done