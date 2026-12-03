@echo off
REM Lance IVORY NUTS en local (test + administration).
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Creation de l'environnement virtuel...
  where py >nul 2>nul && (py -3 -m venv .venv) || (python -m venv .venv)
  if errorlevel 1 (
    echo ERREUR : Python 3.10+ est requis. Installez-le depuis python.org puis relancez.
    pause
    exit /b 1
  )
  call .venv\Scripts\activate.bat
  python -m pip install --upgrade pip
  python -m pip install -r requirements.txt
  if errorlevel 1 (
    echo ERREUR pendant l'installation des dependances.
    pause
    exit /b 1
  )
) else (
  call .venv\Scripts\activate.bat
)
if not exist ".env" copy ".env.example" ".env" >nul
echo.
echo  Site    : http://127.0.0.1:5000
echo  Portail : http://127.0.0.1:5000/portail
echo  Admin   : http://127.0.0.1:5000/admin
echo  Acces   : Admin / Admin123  (modifiable dans Mon compte)
echo.
python app.py
pause
