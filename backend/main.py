import re

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

app = FastAPI()

class HelloRequest(BaseModel):
    name: str

class HelloResponse(BaseModel):
    message: str

@app.post("/hello", response_model=HelloResponse)
async def hello(req: HelloRequest) -> HelloResponse:
    name = req.name.strip()
    if not name:
        return HelloResponse(message="Hello, stranger")
    if not re.fullmatch(r"[A-Za-z ]+", name):
        raise HTTPException(status_code=400, detail="Name must contain only letters and spaces")
    return HelloResponse(message=f"Hello, {name}")
