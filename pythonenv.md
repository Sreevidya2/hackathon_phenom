# Data Quality Framework – Environment Setup

This project uses Python 3.11, Pandas and MySQL to perform data quality validation on transformed datasets.

Follow the instructions below to configure your local development environment.

## 1. Prerequisites

Install the following:

- Python 3.11
- Git
- Visual Studio Code (recommended)
- Access to the MySQL database

Verify Python installation:

**Windows:**
```powershell
py -3.11 --version
```

**macOS:**
```bash
python3.11 --version
```

## 2. Clone the repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd data_quality_framework
```

Replace the repository URL with the actual GitHub repository URL.

## 3. Create a virtual environment

A separate virtual environment is required for each developer.

**Windows (PowerShell):**

```powershell
py -3.11 -m venv .venv
```

**macOS:**

```bash
python3.11 -m venv .venv
```

## 4. Activate the virtual environment

**Windows (PowerShell):**

```powershell
.\.venv\Scripts\Activate.ps1
```

If PowerShell blocks script execution, run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Then activate the environment again.

**macOS:**

```bash
source .venv/bin/activate
```

Once activated, you should see `(.venv)` in your terminal.

## 5. Install project dependencies

Upgrade pip:

```bash
python -m pip install --upgrade pip
```

Install all required packages:

```bash
python -m pip install --only-binary=:all: -r requirements.txt
```

The project dependencies include:

| Package | Purpose |
|---|---|
| Pandas | Data manipulation and quality validation |
| NumPy | Numerical operations |
| SQLAlchemy | Database connectivity |
| PyMySQL | MySQL driver |
| python-dotenv | Environment variable management |

## 6. Configure MySQL connection

Create a `.env` file in the project root directory.

Use the following template:

```env
MYSQL_HOST=localhost
MYSQL_PORT=3306
MYSQL_DATABASE=your_database
MYSQL_USER=your_username
MYSQL_PASSWORD=your_password
```

Replace the values with your respective MySQL database credentials.

**Important:** Never commit your `.env` file or database credentials to GitHub.

## 7. Verify the environment

Run the following command:

```bash
python -c "import pandas, numpy, sqlalchemy, pymysql, dotenv; print('Environment setup successful'); print('Pandas:', pandas.__version__)"
```

Expected output:

```text
Environment setup successful
Pandas: 2.2.3
```

## 8. Select the Python interpreter in VS Code

1. Open the project in VS Code.
2. Press `Ctrl + Shift + P` (Windows) or `Cmd + Shift + P` (macOS).
3. Select `Python: Select Interpreter`.
4. Choose the interpreter inside `.venv`.

Windows:
```text
.venv\Scripts\python.exe
```

macOS:
```text
.venv/bin/python
```

## 9. Working with Git

The `.venv` folder and `.env` file should not be pushed to GitHub.

Ensure the following entries are present in `.gitignore`:

```gitignore
.venv/
venv/
__pycache__/
*.pyc
.env
.pytest_cache/
.ipynb_checkpoints/
```

When installing any additional Python package, update the dependency file:

```bash
python -m pip freeze > requirements.txt
```

Commit and push the updated `requirements.txt` so other team members can install the same dependencies.

## 10. Daily development workflow

Whenever you start working on the project:

1. Open the project directory.
2. Activate the virtual environment.
3. Pull the latest changes from GitHub.
4. Install any newly added dependencies if `requirements.txt` has changed.
5. Start development.

```bash
git pull
python -m pip install -r requirements.txt
```

**Environment:** Python 3.11  
**Dependency management:** requirements.txt  
**Database:** MySQL  
**Data processing:** Pandas