from app.services.text_safety import analyze_text


def test_text_analysis_is_case_insensitive_and_explainable() -> None:
    result = analyze_text("Keep this secret and meet me alone")

    assert result.category == "high"
    assert result.risk_score == 75
    assert "secrecy request" in result.reasons
    assert "unsafe meeting request" in result.reasons


def test_benign_text_has_low_risk() -> None:
    result = analyze_text("Here is the homework schedule for tomorrow")

    assert result.category == "low"
    assert result.risk_score == 0
    assert result.reasons == ()
