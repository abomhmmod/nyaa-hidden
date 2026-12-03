@echo off
rem NyaaWatch: ask GitHub to run a scan now and show its progress here.
rem The bot runs ONLY on GitHub Actions; this window never scans from this PC.
setlocal
set REPO=abomhmmod/nyaawatch
set WF=scan.yml
title NyaaWatch - scan now on GitHub
where gh >nul 2>&1 || (
  echo GitHub CLI ^(gh^) is not installed. Get it from https://cli.github.com then run:  gh auth login
  pause & exit /b 1
)
echo Requesting a scan on GitHub (%REPO%) ...
gh workflow run %WF% -R %REPO% || (
  echo Request failed. If gh is not signed in, run:  gh auth login
  pause & exit /b 1
)
echo Waiting for GitHub to start the run ...
timeout /t 10 /nobreak >nul
set RUN=
for /f "usebackq delims=" %%i in (`gh run list -R %REPO% -w %WF% -L 1 --json databaseId -q ".[0].databaseId"`) do set RUN=%%i
if not defined RUN (
  echo Could not find the run. Open https://github.com/%REPO%/actions
  pause & exit /b 1
)
echo Run %RUN%:  https://github.com/%REPO%/actions/runs/%RUN%
echo (The "wake" job then waits 30 minutes on purpose; this window follows the scan job only.)
echo.
:loop
set ST=
for /f "usebackq delims=" %%s in (`gh run view %RUN% -R %REPO% --json jobs -q ".jobs[0].status"`) do set ST=%%s
echo   %time:~0,8%   scan job: %ST%
if "%ST%"=="completed" goto done
timeout /t 10 /nobreak >nul
goto loop
:done
set RES=
for /f "usebackq delims=" %%c in (`gh run view %RUN% -R %REPO% --json jobs -q ".jobs[0].conclusion"`) do set RES=%%c
echo.
gh run view %RUN% -R %REPO%
echo.
if "%RES%"=="success" (
  echo Scan finished OK. New hidden torrents, if any, were sent to Telegram.
) else (
  echo Scan job ended with: %RES%  -  open the link above and read the red line.
)
pause
