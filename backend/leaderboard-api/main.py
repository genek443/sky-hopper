from contextlib import asynccontextmanager
from datetime import datetime
from typing import Optional

import os
import asyncpg
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, constr, conint

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://skyhopper:skyhopper@localhost:5432/skyhopper")
pool: asyncpg.Pool | None = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    global pool
    pool = await asyncpg.create_pool(DATABASE_URL, min_size=2, max_size=10)
    async with pool.acquire() as conn:
        await conn.execute("""
            CREATE TABLE IF NOT EXISTS scores (
                id         SERIAL PRIMARY KEY,
                player_name VARCHAR(16) NOT NULL,
                score       INTEGER NOT NULL,
                device_id   VARCHAR(64),
                created_at  TIMESTAMPTZ DEFAULT NOW()
            );
            CREATE INDEX IF NOT EXISTS idx_scores_score ON scores(score DESC);
            CREATE INDEX IF NOT EXISTS idx_scores_device ON scores(device_id);
        """)
    yield
    await pool.close()


app = FastAPI(title="Sky Hopper Leaderboard API", version="1.0.0", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


class SubmitScoreRequest(BaseModel):
    player_name: constr(min_length=1, max_length=16)
    score: conint(ge=0, le=9_999_999)
    device_id: Optional[str] = None


class ScoreEntry(BaseModel):
    id: int
    player_name: str
    score: int
    created_at: str


class LeaderboardResponse(BaseModel):
    scores: list[ScoreEntry]
    player_rank: Optional[int] = None


@app.get("/health")
async def health():
    return {"status": "ok", "timestamp": datetime.utcnow().isoformat()}


@app.get("/scores", response_model=LeaderboardResponse)
async def get_scores(
    limit: int = Query(default=10, ge=1, le=50),
    device_id: Optional[str] = Query(default=None)
):
    async with pool.acquire() as conn:
        rows = await conn.fetch(
            "SELECT id, player_name, score, created_at FROM scores ORDER BY score DESC LIMIT $1",
            limit
        )
        scores = [
            ScoreEntry(
                id=r["id"],
                player_name=r["player_name"],
                score=r["score"],
                created_at=r["created_at"].isoformat()
            )
            for r in rows
        ]

        player_rank = None
        if device_id:
            best = await conn.fetchval(
                "SELECT score FROM scores WHERE device_id=$1 ORDER BY score DESC LIMIT 1",
                device_id
            )
            if best is not None:
                rank = await conn.fetchval(
                    "SELECT COUNT(*)+1 FROM scores WHERE score > $1",
                    best
                )
                player_rank = rank

    return LeaderboardResponse(scores=scores, player_rank=player_rank)


@app.post("/scores", response_model=LeaderboardResponse, status_code=201)
async def submit_score(body: SubmitScoreRequest):
    async with pool.acquire() as conn:
        if body.device_id:
            existing = await conn.fetchval(
                "SELECT score FROM scores WHERE device_id=$1 ORDER BY score DESC LIMIT 1",
                body.device_id
            )
            if existing is not None and existing >= body.score:
                raise HTTPException(status_code=400, detail="Score not higher than existing best")

        await conn.execute(
            "INSERT INTO scores (player_name, score, device_id) VALUES ($1, $2, $3)",
            body.player_name, body.score, body.device_id
        )

        rows = await conn.fetch(
            "SELECT id, player_name, score, created_at FROM scores ORDER BY score DESC LIMIT 10"
        )
        scores = [
            ScoreEntry(
                id=r["id"],
                player_name=r["player_name"],
                score=r["score"],
                created_at=r["created_at"].isoformat()
            )
            for r in rows
        ]

        player_rank = None
        if body.device_id:
            player_rank = await conn.fetchval(
                "SELECT COUNT(*)+1 FROM scores WHERE score > $1",
                body.score
            )

    return LeaderboardResponse(scores=scores, player_rank=int(player_rank) if player_rank else None)
