import traceback

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse

from pydantic import BaseModel, EmailStr

from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

from passlib.context import CryptContext

from datetime import datetime, timezone, timedelta

from jose import jwt

import random

# ============================================================
# FASTAPI
# ============================================================
app = FastAPI()

# ============================================================
# DATABASE
# ============================================================
database_url = URL.create(

    drivername="postgresql",
    username="postgres",
    password="AppGame@",
    host="localhost",
    port=5434,
    database="brain_path_db"
)

engine = create_engine(database_url)

# ============================================================
# PASSWORD HASH
# ============================================================
pwd_context = CryptContext(
    schemes=["argon2"],
    deprecated="auto"
)

# ============================================================
# JWT
# ============================================================
SECRET_KEY = "brain_path_secret_key"
ALGORITHM = "HS256"

# ============================================================
# MODELS
# ============================================================
class RegisterRequest(BaseModel):

    username: str
    email: EmailStr
    password: str
    age: int
    gender: str
    learning_style: str
    preferred_difficulty: str

class SaveSessionRequest(BaseModel):

    user_id: int
    game_id: int

    score: int
    max_possible_score: int

    mistakes: int

    duration_seconds: int

    completion_status: str

    difficulty_at_time: str

    stars_earned: int
    
    hints_used: int

class LoginRequest(BaseModel):

    email: EmailStr
    password: str

class ParentRegisterRequest(BaseModel):
    username: str
    email: EmailStr
    password: str


class ParentLoginRequest(BaseModel):
    email: EmailStr
    password: str

class FollowRequestData(BaseModel):

    parent_id: int

    child_user_id: int
class FollowRequestAction(BaseModel):

    request_id: int

    action: str
# ============================================================
# GLOBAL ERROR HANDLER
# ============================================================
@app.exception_handler(Exception)
async def global_exception_handler(
    request: Request,
    exc: Exception
):

    error_detail = traceback.format_exc()

    print("ERROR:", error_detail)

    return JSONResponse(

        status_code=500,

        content={
            "detail": error_detail
        }
    )

# ============================================================
# HOME
# ============================================================
@app.get("/")
def home():

    return {
        "message": "Brain Path API is running !"
    }

# ============================================================
# REGISTER
# ============================================================
@app.post(
    "/register",
    responses={
        400: {
            "description": "Email already in use"
        }
    }
)

def register(data: RegisterRequest):

    share_code = "BP-" + str(
        random.randint(10000, 99999)
    )

    hashed_password = pwd_context.hash(
        data.password
    )

    with engine.connect() as conn:

        # ================= CHECK EMAIL =================
        existing = conn.execute(

            text("""
                SELECT id
                FROM users
                WHERE email = :email
            """),

            {
                "email": data.email
            }

        ).fetchone()

        if existing:

            raise HTTPException(
                status_code=400,
                detail="Email déjà utilisé"
            )

        # ================= INSERT USER =================
        conn.execute(

    text("""
        INSERT INTO users (

            username,
            email,
            password_hash,
            age,
            gender,
            learning_style,
            preferred_difficulty,
            share_code,
            created_at,
            last_active_at

        )

        VALUES (

            :username,
            :email,
            :password_hash,
            :age,
            :gender,
            :learning_style,
            :preferred_difficulty,
            :share_code,
            :now,
            :now
        )
    """),

    {
        "username": data.username,
        "email": data.email,
        "password_hash": hashed_password,
        "age": data.age,
        "gender": data.gender,
        "learning_style": data.learning_style,
        "preferred_difficulty":
            data.preferred_difficulty,

        "share_code": share_code,

        "now": datetime.now(timezone.utc),
    }
)

        conn.commit()

    return {
    "message": "Compte créé avec succès !",
    "share_code": share_code
}

# ============================================================
# LOGIN
# ============================================================
@app.post(
    "/login",
    responses={
        400: {
            "description":
                "Invalid email or password"
        }
    }
)

def login(data: LoginRequest):

    with engine.connect() as conn:

        # ================= GET USER =================
        user = conn.execute(

            text("""
                SELECT

                    id,
                    username,
                    email,
                    password_hash,
                    share_code,
                    learning_style,
                    preferred_difficulty

                FROM users

                WHERE email = :email
            """),

            {
                "email": data.email
            }

        ).fetchone()

        # ================= EMAIL NOT FOUND =================
        if not user:

            raise HTTPException(
                status_code=400,
                detail="Email introuvable"
            )

        # ================= WRONG PASSWORD =================
        if not pwd_context.verify(
            data.password,
            user.password_hash
        ):

            raise HTTPException(
                status_code=400,
                detail="Mot de passe incorrect"
            )

        # ================= UPDATE LAST ACTIVE =================
        conn.execute(

            text("""
                UPDATE users

                SET last_active_at = :now

                WHERE id = :id
            """),

            {
                "now": datetime.now(timezone.utc),
                "id": user.id
            }
        )

        conn.commit()

    # ================= CREATE TOKEN =================
    token = jwt.encode(

        {
            "user_id": user.id,
            "username": user.username,
            "exp":
                datetime.now(timezone.utc)
                + timedelta(days=7)
        },

        SECRET_KEY,

        algorithm=ALGORITHM
    )

    return {

    "token": token,

    "user": {

        "id": user.id,

        "username": user.username,

        "email": user.email,

        "share_code": user.share_code,

        "learning_style":
            user.learning_style,

        "preferred_difficulty":
            user.preferred_difficulty,
    }
}


@app.get(
    "/profile/{user_id}",
    responses={
        404: {"description": "Utilisateur introuvable"}
    }
)
def get_profile(user_id: int):
    with engine.connect() as conn:
        user = conn.execute(
            text("""
                SELECT 
                    u.id, u.username, u.email, u.age, u.gender,
                    u.learning_style, u.preferred_difficulty,
                    u.total_play_time_minutes, u.created_at,
                    COALESCE(s.total_games, 0) as total_games,
                    COALESCE(s.total_stars, 0) as total_stars,
                    COALESCE(s.average_score, 0) as average_score,
                    COALESCE(s.accuracy_rate, 0) as accuracy_rate,
                    s.best_category, s.favorite_game
                FROM users u
                LEFT JOIN user_statistics s ON u.id = s.user_id
                WHERE u.id = :user_id
            """),
            {"user_id": user_id}
        ).fetchone()

        if not user:
            raise HTTPException(status_code=404, detail="Utilisateur introuvable")

    return {
            "id"                    : user.id,
            "username"              : user.username,
            "email"                 : user.email,
            "age"                   : user.age,
            "gender"                : user.gender,
            "learning_style"        : user.learning_style,
            "preferred_difficulty"  : user.preferred_difficulty,
            "total_play_time_minutes": user.total_play_time_minutes,
            "total_games"           : user.total_games,
            "total_stars"           : user.total_stars,
            "average_score"         : user.average_score,
            "accuracy_rate"         : user.accuracy_rate,
            "best_category"         : user.best_category,
            "favorite_game"         : user.favorite_game,
    }
@app.post("/save-session")
def save_session(data: SaveSessionRequest):

    with engine.connect() as conn:

        conn.execute(

            text("""
                INSERT INTO game_sessions (

                    user_id,
                    game_id,

                    score,
                    max_possible_score,

                    mistakes,

                    hints_used,

                    duration_seconds,

                    completion_status,

                    difficulty_at_time,

                    stars_earned
                )

                VALUES (

                    :user_id,
                    :game_id,

                    :score,
                    :max_possible_score,

                    :mistakes,

                    :hints_used,

                    :duration_seconds,

                    :completion_status,

                    :difficulty_at_time,

                    :stars_earned
                )
            """),

            {
                "user_id": data.user_id,
                "game_id": data.game_id,

                "score": data.score,
                "max_possible_score":
                    data.max_possible_score,

                "mistakes": data.mistakes,

                "hints_used": data.hints_used,

                "duration_seconds":
                    data.duration_seconds,

                "completion_status":
                    data.completion_status,

                "difficulty_at_time":
                    data.difficulty_at_time,

                "stars_earned":
                    data.stars_earned,
            }
        )

        conn.commit()

    return {
        "message": "Session enregistrée !"
    }
# ==================================================
# PARENT REGISTER
# ==================================================
@app.post(
    "/parent/register",
    responses={
        400: {
            "description": "Email already exists"
        }
    }
)

def parent_register(data: ParentRegisterRequest):

    with engine.connect() as conn:

        # ================= CHECK EMAIL =================
        existing_parent = conn.execute(

            text("""
                SELECT id
                FROM parents
                WHERE email = :email
            """),

            {
                "email": data.email
            }

        ).fetchone()

        # ================= EMAIL EXISTS =================
        if existing_parent:

            raise HTTPException(
                status_code=400,
                detail="Email already exists"
            )

        # ================= HASH PASSWORD =================
        hashed_password = pwd_context.hash(
            data.password
        )

        # ================= INSERT PARENT =================
        parent = conn.execute(

            text("""
                INSERT INTO parents (

                    username,
                    email,
                    password_hash,
                    created_at

                )

                VALUES (

                    :username,
                    :email,
                    :password_hash,
                    :created_at
                )

                RETURNING id
            """),

            {
                "username": data.username,
                "email": data.email,
                "password_hash": hashed_password,
                "created_at": datetime.now(timezone.utc)
            }

        ).fetchone()

        conn.commit()

    return {

        "message": "Parent registered successfully",

        "parent_id": parent.id
    }


# ==================================================
# PARENT LOGIN
# ==================================================
@app.post(
    "/parent/login",
    responses={
        401: {
            "description": "Invalid email or password"
        }
    }
)

def parent_login(data: ParentLoginRequest):

    with engine.connect() as conn:

        # ================= GET PARENT =================
        parent = conn.execute(

            text("""
                SELECT

                    id,
                    username,
                    email,
                    password_hash

                FROM parents

                WHERE email = :email
            """),

            {
                "email": data.email
            }

        ).fetchone()

        # ================= EMAIL NOT FOUND =================
        if not parent:

            raise HTTPException(
                status_code=401,
                detail="Invalid email or password"
            )

        # ================= VERIFY PASSWORD =================
        valid_password = pwd_context.verify(

            data.password,

            parent.password_hash
        )

        if not valid_password:

            raise HTTPException(
                status_code=401,
                detail="Invalid email or password"
            )

    # ================= CREATE TOKEN =================
    token = jwt.encode(

        {
            "parent_id": parent.id,
            "username": parent.username,
            "role": "parent",

            "exp":
                datetime.now(timezone.utc)
                + timedelta(days=7)
        },

        SECRET_KEY,

        algorithm=ALGORITHM
    )

    return {

        "message": "Login successful",

        "token": token,

        "parent": {

            "id": parent.id,
            "username": parent.username,
            "email": parent.email
        }
    }
# ============================================================
# SEARCH CHILD
# ============================================================
@app.get("/search-child", responses={404: {"description": "Child not found"}})

def search_child(query: str):

    with engine.connect() as conn:

        # ================= SEARCH USER =================
        child = conn.execute(

            text("""
                SELECT

                    id,
                    username,
                    email,
                    share_code

                FROM users

                WHERE

                    username ILIKE :query

                    OR

                    share_code ILIKE :query

                LIMIT 1
            """),

            {
                "query": f"%{query}%"
            }

        ).fetchone()

        # ================= NOT FOUND =================
        if not child:

            raise HTTPException(
                status_code=404,
                detail="Child not found"
            )

    return {

        "id": child.id,

        "username": child.username,

        "email": child.email,

        "share_code": child.share_code
    }
# ============================================================
# SEND FOLLOW REQUEST
# ============================================================
@app.post(
    "/send-follow-request",
    responses={
        400: {
            "description": "Request already exists"
        }
    }
)

def send_follow_request(data: FollowRequestData):

    with engine.connect() as conn:

        # ================= CHECK EXISTING REQUEST =================
        existing_request = conn.execute(

            text("""
                SELECT id

                FROM follow_requests

                WHERE

                    parent_id = :parent_id

                    AND

                    child_user_id = :child_user_id

                    AND

                    status = 'pending'
            """),

            {
                "parent_id": data.parent_id,
                "child_user_id": data.child_user_id
            }

        ).fetchone()

        # ================= REQUEST EXISTS =================
        if existing_request:

            raise HTTPException(
                status_code=400,
                detail="Request already sent"
            )

        # ================= INSERT REQUEST =================
        conn.execute(

            text("""
                INSERT INTO follow_requests (

                    parent_id,
                    child_user_id,
                    status,
                    created_at

                )

                VALUES (

                    :parent_id,
                    :child_user_id,
                    'pending',
                    :created_at
                )
            """),

            {
                "parent_id": data.parent_id,
                "child_user_id": data.child_user_id,
                "created_at": datetime.now(timezone.utc)
            }

        )

        conn.commit()

    return {

        "message": "Follow request sent successfully"
    }
# ============================================================
# GET CHILD FOLLOW REQUESTS
# ============================================================
@app.get(
    "/child-follow-requests/{child_id}",
    responses={
        404: {
            "description": "No requests found"
        }
    }
)

def get_child_follow_requests(child_id: int):

    with engine.connect() as conn:

        # ================= GET REQUESTS =================
        requests = conn.execute(

            text("""
                SELECT

                    fr.id,
                    p.username,
                    fr.created_at

                FROM follow_requests fr

                JOIN parents p
                ON fr.parent_id = p.id

                WHERE

                    fr.child_user_id = :child_id

                    AND

                    fr.status = 'pending'

                ORDER BY fr.created_at DESC
            """),

            {
                "child_id": child_id
            }

        ).fetchall()

        # ================= NO REQUESTS =================
        if not requests:

            raise HTTPException(
                status_code=404,
                detail="No requests found"
            )

    # ================= FORMAT RESPONSE =================
    return {

        "requests": [

            {
                "request_id": request.id,

                "parent_name": request.username,

                "created_at": request.created_at
            }

            for request in requests
        ]
    }
# ============================================================
# HANDLE FOLLOW REQUEST
# ============================================================
@app.post("/handle-follow-request",
    responses={
        404: {
            "description": "No requests found"
        } ,
        400: {
            "description": "Invalid action"
        } 
        }

        )
        
def handle_follow_request(data: FollowRequestAction):

    with engine.connect() as conn:

        # ================= GET REQUEST =================
        request_data = conn.execute(

            text("""
                SELECT

                    parent_id,
                    child_user_id,
                    status

                FROM follow_requests

                WHERE id = :request_id
            """),

            {
                "request_id": data.request_id
            }

        ).fetchone()

        # ================= REQUEST NOT FOUND =================
        if not request_data:

            raise HTTPException(
                status_code=404,
                detail="Request not found"
            )

        # ================= ALREADY HANDLED =================
        if request_data.status != "pending":

            raise HTTPException(
                status_code=400,
                detail="Request already handled"
            )

# ============================================================
# ACCEPT FOLLOW REQUEST
# ============================================================
@app.post("/accept-follow-request", responses={404: {"description": "Request not found"}})

def accept_follow_request(data: dict):

    request_id = data.get("request_id")

    with engine.connect() as conn:

        # ================= GET REQUEST =================
        request = conn.execute(

            text("""
                SELECT

                    parent_id,
                    child_user_id

                FROM follow_requests

                WHERE id = :request_id
            """),

            {
                "request_id": request_id
            }

        ).fetchone()

        # ================= REQUEST NOT FOUND =================
        if not request:

            raise HTTPException(
                status_code=404,
                detail="Request not found"
            )

        # ================= UPDATE REQUEST =================
        conn.execute(

            text("""
                UPDATE follow_requests

                SET status = 'accepted'

                WHERE id = :request_id
            """),

            {
                "request_id": request_id
            }
        )

        # ================= INSERT FOLLOW =================
        conn.execute(

            text("""
                INSERT INTO parent_follows (

                    parent_id,
                    child_user_id

                )

                VALUES (

                    :parent_id,
                    :child_user_id
                )
            """),

            {
                "parent_id": request.parent_id,
                "child_user_id":
                    request.child_user_id
            }
        )

        conn.commit()

    return {

        "message":
            "Request accepted successfully"
    }


# ============================================================
# REJECT FOLLOW REQUEST
# ============================================================
@app.post("/reject-follow-request")

def reject_follow_request(data: dict):

    request_id = data.get("request_id")

    with engine.connect() as conn:

        conn.execute(

            text("""
                UPDATE follow_requests

                SET status = 'rejected'

                WHERE id = :request_id
            """),

            {
                "request_id": request_id
            }
        )

        conn.commit()

    return {

        "message":
            "Request rejected successfully"
    }


# ============================================================
# GET PARENT CHILDREN
# ============================================================
@app.get("/parent-children/{parent_id}")

def get_parent_children(parent_id: int):

    with engine.connect() as conn:

        children = conn.execute(

            text("""
                SELECT

                    u.id,
                    u.username,
                    u.email,
                    u.learning_style,
                    u.preferred_difficulty

                FROM parent_follows pf

                JOIN users u
                ON pf.child_user_id = u.id

                WHERE pf.parent_id = :parent_id

                ORDER BY pf.followed_at DESC
            """),

            {
                "parent_id": parent_id
            }

        ).fetchall()

    return {

        "children": [

            {
                "id": child.id,
                "username": child.username,
                "email": child.email,
                "learning_style":
                    child.learning_style,
                "difficulty":
                    child.preferred_difficulty,
            }

            for child in children
        ]
    }
# ============================================================
# GET CHILD PARENTS
# ============================================================
@app.get("/child-parents/{child_id}")

def get_child_parents(child_id: int):

    with engine.connect() as conn:

        parents = conn.execute(

            text("""
                SELECT

                    p.id,
                    p.username,
                    p.email

                FROM parent_follows pf

                JOIN parents p
                ON pf.parent_id = p.id

                WHERE pf.child_user_id = :child_id

                ORDER BY pf.followed_at DESC
            """),

            {
                "child_id": child_id
            }

        ).fetchall()

    return {

        "parents": [

            {
                "id": parent.id,
                "username": parent.username,
                "email": parent.email,
            }

            for parent in parents
        ]
    }

# ============================================================
# PARENT DASHBOARD
# ============================================================
@app.get("/parent-dashboard/{parent_id}")

def parent_dashboard(parent_id: int):

    with engine.connect() as conn:

        result = conn.execute(

            text("""
                SELECT

                    u.id,
                    u.username,

                    COUNT(gs.id) AS total_games,

                    COALESCE(
                        ROUND(AVG(gs.score)),
                        0
                    ) AS average_score,

                    -- ACCURACY REAL
                    COALESCE(
                        ROUND(
                            AVG(
                                CASE
                                    WHEN
                                        (
                                            gs.score + gs.mistakes
                                        ) = 0
                                    THEN 0

                                    ELSE
                                        (
                                            gs.score::float
                                            /
                                            (
                                                gs.score
                                                + gs.mistakes
                                            )
                                        ) * 100
                                END
                            )
                        ),
                        0
                    ) AS accuracy_rate,

                    COALESCE(
                        SUM(gs.stars_earned),
                        0
                    ) AS total_stars,

                    COALESCE(
                        SUM(gs.mistakes),
                        0
                    ) AS total_mistakes

                FROM parent_follows pf

                JOIN users u
                    ON pf.child_user_id = u.id

                LEFT JOIN game_sessions gs
                    ON gs.user_id = u.id

                WHERE pf.parent_id = :parent_id

                GROUP BY
                    u.id,
                    u.username

                ORDER BY u.username
            """),

            {
                "parent_id": parent_id
            }

        ).fetchall()

    children = []

    for row in result:

        children.append({

            "username": row.username,

            "total_games": int(row.total_games),

            "average_score": int(row.average_score),

            "accuracy_rate": int(row.accuracy_rate),

            "favorite_game": "Brain Game",

            "total_stars": int(row.total_stars),

            "total_mistakes": int(row.total_mistakes),
        })

    return {
        "children": children
    }