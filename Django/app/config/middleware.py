from time import perf_counter
from prometheus_client import Counter, Histogram

REQUESTS = Counter("django_http_requests_total", "Django HTTP requests", ["method", "status"])
LATENCY = Histogram("django_http_request_duration_seconds", "Django request latency", ["method"])

class RequestMetricsMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        started = perf_counter()
        response = self.get_response(request)
        if request.path not in ("/metrics/", "/healthz/", "/readyz/"):
            REQUESTS.labels(request.method, str(response.status_code)).inc()
            LATENCY.labels(request.method).observe(perf_counter() - started)
        return response
