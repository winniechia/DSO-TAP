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


def test_deployment_quality_gate_demo():
    assert False, "Intentional quality gate failure"
