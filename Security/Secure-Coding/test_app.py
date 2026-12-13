from app import app


def test_home():
    client = app.test_client()
    response = client.get("/")

    assert response.status_code == 200
    assert response.json["application"] == "DSO-TAP Software Factory"
    assert response.json["version"] == "1.0.0"
    assert response.json["message"] == "Hello from Software Factory!"


def test_health():
    client = app.test_client()
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json["status"] == "healthy"


def test_invalid_endpoint():
    client = app.test_client()
    response = client.get("/invalid")

    assert response.status_code == 404


def test_health_rejects_post():
    with app.test_client() as client:
        response = client.post("/health")
        assert response.status_code == 405


def test_content_type_protection():
    response = app.test_client().get("/")
    assert response.headers.get("X-Content-Type-Options") == "nosniff"


def test_clickjacking_protection():
    response = app.test_client().get("/")
    assert response.headers.get("X-Frame-Options") == "DENY"


def test_content_security_policy():
    response = app.test_client().get("/")
    assert response.headers.get("Content-Security-Policy") == (
        "default-src 'none'; frame-ancestors 'none'"
    )


def test_referrer_protection():
    response = app.test_client().get("/")
    assert response.headers.get("Referrer-Policy") == "no-referrer"


def test_cache_protection():
    response = app.test_client().get("/")
    assert response.headers.get("Cache-Control") == "no-store"


def test_error_response_protection():
    client = app.test_client()
    for response in (
        client.get("/invalid"),
        client.post("/health"),
    ):
        assert response.headers.get("X-Content-Type-Options") == "nosniff"
        assert response.headers.get("X-Frame-Options") == "DENY"
        assert response.headers.get("Cache-Control") == "no-store"


def test_security_headers_on_all_response_types():
    client = app.test_client()

    expected_headers = {
        "X-Content-Type-Options": "nosniff",
        "X-Frame-Options": "DENY",
        "Content-Security-Policy": (
            "default-src 'none'; frame-ancestors 'none'"
        ),
        "Referrer-Policy": "no-referrer",
        "Cache-Control": "no-store",
    }

    responses = (
        (client.get("/"), 200),
        (client.get("/health"), 200),
        (client.get("/invalid"), 404),
        (client.post("/health"), 405),
    )

    for response, expected_status in responses:
        assert response.status_code == expected_status
        for header, expected_value in expected_headers.items():
            assert response.headers.get(header) == expected_value
