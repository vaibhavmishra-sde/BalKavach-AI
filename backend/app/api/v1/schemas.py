from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator


class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class UserResponse(BaseModel):
    id: int
    email: EmailStr
    is_active: bool

    model_config = ConfigDict(from_attributes=True)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


class ChildCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    age: int = Field(ge=1, le=18)


class ChildResponse(ChildCreate):
    id: int
    model_config = ConfigDict(from_attributes=True)


class ActivityCreate(BaseModel):
    kind: str = Field(min_length=1, max_length=40)
    content: str = Field(min_length=1, max_length=10_000)
    risk_score: int = Field(default=0, ge=0, le=100)


class ActivityResponse(ActivityCreate):
    id: int
    child_id: int
    model_config = ConfigDict(from_attributes=True)


class AlertResponse(BaseModel):
    id: int
    child_id: int
    severity: str
    title: str
    description: str
    status: str
    model_config = ConfigDict(from_attributes=True)


class TextAnalysisRequest(BaseModel):
    text: str = Field(min_length=1, max_length=10_000)


class TextAnalysisResponse(BaseModel):
    risk_score: int
    category: str
    confidence: float
    reasons: list[str]
    activity_id: int
