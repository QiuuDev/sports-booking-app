from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import create_engine, Column, Integer, String, Text, DECIMAL, DateTime, Boolean, JSON, Enum, ForeignKey, Index
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, Session, relationship
from pydantic import BaseModel, EmailStr
from passlib.context import CryptContext
from jose import JWTError, jwt
from datetime import datetime, timedelta
from typing import List, Optional
import os
from enum import Enum as PyEnum

# Database configuration
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "mysql+mysqlconnector://ISI_DB_USER_ANDA_DISINI:ISI_DB_PASSWORD_ANDA_DISINI@localhost/sports_booking_db",
)
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

# Security
SECRET_KEY = os.getenv("SECRET_KEY", "ISI_JWT_SECRET_KEY_ANDA_DISINI")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
security = HTTPBearer()

app = FastAPI(title="Sports Booking API", version="1.0.0")

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Database Models
class BookingStatus(PyEnum):
    PENDING = "pending"
    CONFIRMED = "confirmed"
    CANCELLED = "cancelled"
    COMPLETED = "completed"

class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(255), nullable=False)
    email = Column(String(255), unique=True, nullable=False)
    phone = Column(String(20))
    password_hash = Column(String(255), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    bookings = relationship("Booking", back_populates="user")

class Field(Base):
    __tablename__ = "fields"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(255), nullable=False)
    address = Column(Text, nullable=False)
    sport_type = Column(String(100), nullable=False)
    price_per_hour = Column(DECIMAL(10, 2), nullable=False)
    description = Column(Text)
    facilities = Column(JSON)
    images = Column(JSON)
    rating = Column(DECIMAL(3, 2), default=0.0)
    total_reviews = Column(Integer, default=0)
    latitude = Column(DECIMAL(10, 8))
    longitude = Column(DECIMAL(11, 8))
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    bookings = relationship("Booking", back_populates="field")

class Booking(Base):
    __tablename__ = "bookings"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    field_id = Column(Integer, ForeignKey("fields.id"), nullable=False)
    start_time = Column(DateTime, nullable=False)
    end_time = Column(DateTime, nullable=False)
    total_price = Column(DECIMAL(10, 2), nullable=False)
    status = Column(Enum(BookingStatus), default=BookingStatus.PENDING)
    booking_date = Column(DateTime, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    user = relationship("User", back_populates="bookings")
    field = relationship("Field", back_populates="bookings")

# Pydantic Models
class UserCreate(BaseModel):
    name: str
    email: EmailStr
    phone: Optional[str] = None
    password: str

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class UserResponse(BaseModel):
    id: int
    name: str
    email: str
    phone: Optional[str]
    created_at: datetime

class Token(BaseModel):
    access_token: str
    token_type: str
    user: UserResponse

class FieldResponse(BaseModel):
    id: int
    name: str
    address: str
    sport_type: str
    price_per_hour: float
    description: Optional[str]
    facilities: Optional[List[str]]
    images: Optional[List[str]]
    rating: float
    total_reviews: int
    latitude: Optional[float]
    longitude: Optional[float]

class BookingCreate(BaseModel):
    field_id: int
    start_time: datetime
    end_time: datetime
    booking_date: datetime

class BookingResponse(BaseModel):
    id: int
    field: FieldResponse
    start_time: datetime
    end_time: datetime
    total_price: float
    status: str
    booking_date: datetime
    created_at: datetime

# Dependency
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# Auth functions
def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

def get_password_hash(password):
    return pwd_context.hash(password)

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=15)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security), db: Session = Depends(get_db)):
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(credentials.credentials, SECRET_KEY, algorithms=[ALGORITHM])
        email: str = payload.get("sub")
        if email is None:
            raise credentials_exception
    except JWTError:
        raise credentials_exception
    
    user = db.query(User).filter(User.email == email).first()
    if user is None:
        raise credentials_exception
    return user

# API Routes
@app.post("/auth/register", response_model=Token)
def register(user: UserCreate, db: Session = Depends(get_db)):
    # Check if user exists
    db_user = db.query(User).filter(User.email == user.email).first()
    if db_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    # Create new user
    hashed_password = get_password_hash(user.password)
    db_user = User(
        name=user.name,
        email=user.email,
        phone=user.phone,
        password_hash=hashed_password
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    
    # Create access token
    access_token_expires = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": db_user.email}, expires_delta=access_token_expires
    )
    
    user_response = UserResponse(
        id=db_user.id,
        name=db_user.name,
        email=db_user.email,
        phone=db_user.phone,
        created_at=db_user.created_at
    )
    
    return {"access_token": access_token, "token_type": "bearer", "user": user_response}

@app.post("/auth/login", response_model=Token)
def login(user_credentials: UserLogin, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == user_credentials.email).first()
    
    if not user or not verify_password(user_credentials.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password"
        )
    
    access_token_expires = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": user.email}, expires_delta=access_token_expires
    )
    
    user_response = UserResponse(
        id=user.id,
        name=user.name,
        email=user.email,
        phone=user.phone,
        created_at=user.created_at
    )
    
    return {"access_token": access_token, "token_type": "bearer", "user": user_response}

@app.get("/fields", response_model=List[FieldResponse])
def get_fields(query: Optional[str] = None, db: Session = Depends(get_db)):
    fields_query = db.query(Field).filter(Field.is_active == True)
    
    if query:
        fields_query = fields_query.filter(
            (Field.name.contains(query)) | (Field.address.contains(query))
        )
    
    fields = fields_query.all()
    return fields

@app.get("/fields/{field_id}", response_model=FieldResponse)
def get_field(field_id: int, db: Session = Depends(get_db)):
    field = db.query(Field).filter(Field.id == field_id, Field.is_active == True).first()
    if not field:
        raise HTTPException(status_code=404, detail="Field not found")
    return field

@app.post("/bookings", response_model=BookingResponse)
def create_booking(booking: BookingCreate, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    # Check if field exists
    field = db.query(Field).filter(Field.id == booking.field_id, Field.is_active == True).first()
    if not field:
        raise HTTPException(status_code=404, detail="Field not found")
    
    # Check for conflicting bookings
    conflicting_booking = db.query(Booking).filter(
        Booking.field_id == booking.field_id,
        Booking.booking_date == booking.booking_date.date(),
        Booking.status.in_([BookingStatus.PENDING, BookingStatus.CONFIRMED]),
        ((Booking.start_time <= booking.start_time) & (Booking.end_time > booking.start_time)) |
        ((Booking.start_time < booking.end_time) & (Booking.end_time >= booking.end_time)) |
        ((Booking.start_time >= booking.start_time) & (Booking.end_time <= booking.end_time))
    ).first()
    
    if conflicting_booking:
        raise HTTPException(status_code=400, detail="Time slot not available")
    
    # Calculate total price
    duration_hours = (booking.end_time - booking.start_time).total_seconds() / 3600
    total_price = float(field.price_per_hour) * duration_hours
    
    # Create booking
    db_booking = Booking(
        user_id=current_user.id,
        field_id=booking.field_id,
        start_time=booking.start_time,
        end_time=booking.end_time,
        total_price=total_price,
        booking_date=booking.booking_date,
        status=BookingStatus.CONFIRMED
    )
    
    db.add(db_booking)
    db.commit()
    db.refresh(db_booking)
    
    # Return booking with field details
    field_response = FieldResponse(
        id=field.id,
        name=field.name,
        address=field.address,
        sport_type=field.sport_type,
        price_per_hour=float(field.price_per_hour),
        description=field.description,
        facilities=field.facilities,
        images=field.images,
        rating=float(field.rating),
        total_reviews=field.total_reviews,
        latitude=float(field.latitude) if field.latitude else None,
        longitude=float(field.longitude) if field.longitude else None
    )
    
    return BookingResponse(
        id=db_booking.id,
        field=field_response,
        start_time=db_booking.start_time,
        end_time=db_booking.end_time,
        total_price=float(db_booking.total_price),
        status=db_booking.status.value,
        booking_date=db_booking.booking_date,
        created_at=db_booking.created_at
    )

@app.get("/users/me/bookings", response_model=List[BookingResponse])
def get_user_bookings(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    bookings = db.query(Booking).filter(Booking.user_id == current_user.id).order_by(Booking.created_at.desc()).all()
    
    booking_responses = []
    for booking in bookings:
        field = booking.field
        field_response = FieldResponse(
            id=field.id,
            name=field.name,
            address=field.address,
            sport_type=field.sport_type,
            price_per_hour=float(field.price_per_hour),
            description=field.description,
            facilities=field.facilities,
            images=field.images,
            rating=float(field.rating),
            total_reviews=field.total_reviews,
            latitude=float(field.latitude) if field.latitude else None,
            longitude=float(field.longitude) if field.longitude else None
        )
        
        booking_responses.append(BookingResponse(
            id=booking.id,
            field=field_response,
            start_time=booking.start_time,
            end_time=booking.end_time,
            total_price=float(booking.total_price),
            status=booking.status.value,
            booking_date=booking.booking_date,
            created_at=booking.created_at
        ))
    
    return booking_responses

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
