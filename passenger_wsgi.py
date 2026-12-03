"""
Point d'entrée pour cPanel / Phusion Passenger.

Dans cPanel > Setup Python App :
  - Application root : le dossier du projet (contenant passenger_wsgi.py)
  - Application URL : votre domaine ou sous-domaine
  - Application startup file : passenger_wsgi.py
  - Application Entry point : application

Puis cliquez sur "Restart" après chaque mise à jour.
"""
import os
import sys

PROJECT_ROOT = os.path.dirname(os.path.abspath(__file__))
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

from ivorynuts import create_app  # noqa: E402

application = create_app()
app = application  # certains hébergeurs cherchent "app"
