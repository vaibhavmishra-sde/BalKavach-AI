"""Explainable text safety provider used as the local AI fallback."""

from dataclasses import dataclass
import re


@dataclass(frozen=True)
class TextAnalysis:
    risk_score: int
    category: str
    confidence: float
    reasons: tuple[str, ...]


_PATTERNS: tuple[tuple[str, str, int], ...] = (
    ("threat", "threatening language", 45),
    ("kill", "violent language", 50),
    ("hurt", "violent language", 40),
    ("send me a photo", "grooming signal", 35),
    ("keep this secret", "secrecy request", 30),
    ("meet me alone", "unsafe meeting request", 45),
)


def analyze_text(text: str) -> TextAnalysis:
    normalized = re.sub(r"\s+", " ", text.casefold()).strip()
    matches = [(reason, points) for phrase, reason, points in _PATTERNS if phrase in normalized]
    score = min(100, sum(points for _, points in matches))
    if score >= 70:
        category = "high"
    elif score >= 30:
        category = "medium"
    else:
        category = "low"
    confidence = round(min(0.99, 0.55 + (0.1 * len(matches))), 2) if matches else 0.55
    return TextAnalysis(score, category, confidence, tuple(reason for reason, _ in matches))
