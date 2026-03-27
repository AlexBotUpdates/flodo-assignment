from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List
import sqlite3
import uuid
from datetime import date, datetime
import asyncio

app = FastAPI(title="Flodo API")

# ── CORS ─────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Database ──────────────────────────────────────
DB_PATH = "flodo.db"


def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db():
    conn = get_db()
    conn.execute("""
        CREATE TABLE IF NOT EXISTS tasks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            due_date TEXT NOT NULL,
            status TEXT NOT NULL,
            blocked_by_id TEXT,
            FOREIGN KEY (blocked_by_id) REFERENCES tasks(id)
        )
    """)
    conn.commit()
    conn.close()


init_db()


# ── Models ────────────────────────────────────────
class TaskCreate(BaseModel):
    title: str
    description: str
    due_date: str  # ISO date string
    status: str
    blocked_by_id: Optional[str] = None


class TaskUpdate(BaseModel):
    title: str
    description: str
    due_date: str
    status: str
    blocked_by_id: Optional[str] = None


class TaskOut(BaseModel):
    id: str
    title: str
    description: str
    due_date: str
    status: str
    blocked_by_id: Optional[str] = None


def row_to_dict(row) -> dict:
    return dict(row)


# ── Routes ────────────────────────────────────────
@app.get("/tasks", response_model=List[TaskOut])
async def get_tasks():
    conn = get_db()
    rows = conn.execute("SELECT * FROM tasks").fetchall()
    conn.close()
    return [row_to_dict(r) for r in rows]


@app.post("/tasks", response_model=TaskOut, status_code=201)
async def create_task(task: TaskCreate):
    await asyncio.sleep(2)  # Simulate 2-second delay
    task_id = str(uuid.uuid4())
    conn = get_db()
    conn.execute(
        "INSERT INTO tasks VALUES (?, ?, ?, ?, ?, ?)",
        (task_id, task.title, task.description, task.due_date,
         task.status, task.blocked_by_id),
    )
    conn.commit()
    conn.close()
    return TaskOut(id=task_id, **task.dict())


@app.put("/tasks/{task_id}", response_model=TaskOut)
async def update_task(task_id: str, task: TaskUpdate):
    await asyncio.sleep(2)  # Simulate 2-second delay
    conn = get_db()
    existing = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
    if not existing:
        conn.close()
        raise HTTPException(status_code=404, detail="Task not found")
    conn.execute(
        "UPDATE tasks SET title=?, description=?, due_date=?, status=?, blocked_by_id=? WHERE id=?",
        (task.title, task.description, task.due_date, task.status,
         task.blocked_by_id, task_id),
    )
    conn.commit()
    conn.close()
    return TaskOut(id=task_id, **task.dict())


@app.delete("/tasks/{task_id}", status_code=204)
async def delete_task(task_id: str):
    conn = get_db()
    existing = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
    if not existing:
        conn.close()
        raise HTTPException(status_code=404, detail="Task not found")
    # Clear blocked_by references
    conn.execute("UPDATE tasks SET blocked_by_id = NULL WHERE blocked_by_id = ?", (task_id,))
    conn.execute("DELETE FROM tasks WHERE id = ?", (task_id,))
    conn.commit()
    conn.close()


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)
