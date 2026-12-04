@echo off
chcp 65001 >nul
rem NyaaWatch: يعرض آخر خمسة تشغيلات على GitHub ثمّ يفتح صفحة Actions في المتصفّح.
rem البوت يعمل على GitHub Actions وحده، فسجلّه هناك لا على هذا الحاسوب.
setlocal
set REPO=abomhmmod/nyaawatch
title NyaaWatch - السجلّ على GitHub
where gh >nul 2>&1
if errorlevel 1 (
  echo أداة GitHub ^(gh^) غير مثبّتة، فأفتح الصفحة في المتصفّح وحدها.
) else (
  echo آخر خمسة تشغيلات على GitHub ^(%REPO%^):
  echo.
  gh run list -R %REPO% -L 5 || echo تعذّر جلب القائمة. إن لم تكن gh مسجّلة الدخول فنفّذ:  gh auth login
)
echo.
echo أفتح صفحة التشغيلات في المتصفّح ...
start "" "https://github.com/%REPO%/actions"
pause
