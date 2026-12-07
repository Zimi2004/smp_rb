@echo off
git add .
git commit -m "Update app"
git push -f origin main
call flutter build web --release --base-href "/smp_rb/"
cd build\web
git init
git add .
git commit -m "Deploy to gh-pages"
git push -f https://github.com/Zimi2004/smp_rb.git HEAD:gh-pages
cd ..\..
echo.
echo === ГОТОВО! Сайт обновится через 30-60 секунд ===
pause
