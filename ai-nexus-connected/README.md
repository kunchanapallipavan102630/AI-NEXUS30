# AI NEXUS — connected full stack

## Run backend

Create MySQL database `ai_nexus`; set `MYSQL_*` and `DJANGO_SECRET_KEY` environment variables. The included `database/SmartFactory_Database.sql` holds the real factory data used by the API.

```powershell
cd backend
py -m venv .venv; .\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
mysql -u root -p ai_nexus < ..\database\SmartFactory_Database.sql
python manage.py makemigrations factory
python manage.py migrate
python manage.py import_smartfactory --username admin --password "Your-secure-demo-password"
python manage.py runserver
```

## Run frontend

```powershell
cd frontend
npm install
npm run dev
```

The Vite proxy routes `/api` to Django. In deployments set `VITE_API_URL` and `CORS_ALLOWED_ORIGINS`. JWT access tokens are attached by the Axios interceptor; it silently rotates them via `/api/auth/refresh/` and clears the local session if refresh fails.

Log in with the username and secure password from the import command. The importer reads machines, sensors, health, warehouse, energy, reports, and notifications from the supplied database. It never imports the dump's plaintext passwords.
