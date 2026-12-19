from django.test import SimpleTestCase, TestCase, Client

class HealthTest(SimpleTestCase):
    def test_home(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["service"], "goit-devops-django")

    def test_health(self):
        self.assertEqual(self.client.get("/healthz/").json()["status"], "ok")

    def test_metrics(self):
        self.client.get("/")
        response = self.client.get("/metrics/")
        self.assertEqual(response.status_code, 200)
        self.assertIn(b"django_http_requests_total", response.content)

class DatabaseReadinessTest(TestCase):
    def test_readiness(self):
        response = self.client.get("/readyz/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["database"], "connected")
