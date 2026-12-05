from passlib.context import CryptContext

# PBKDF2 is available through passlib without relying on a version-sensitive
# native bcrypt backend. The algorithm can be upgraded centrally later while
# existing hashes remain verifiable through ``deprecated="auto"``.
pwd_context = CryptContext(schemes=["pbkdf2_sha256"], deprecated="auto")


def hash_password(password: str) -> str:
    return pwd_context.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    return pwd_context.verify(password, password_hash)
