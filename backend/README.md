# Backend

## Run

python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000

## Test

curl -X POST http://localhost:8000/hello -H "Content-Type: application/json" -d '{"name":"Alice"}'
