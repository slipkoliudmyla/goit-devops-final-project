import socket
from django.db import connection, DatabaseError
from django.http import HttpResponse, JsonResponse
from prometheus_client import CONTENT_TYPE_LATEST, generate_latest

def index(request):
    return JsonResponse({"service": "goit-devops-django", "status": "running", "pod": socket.gethostname()})

def health(request):
    return JsonResponse({"status": "ok"})

def ready(request):
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
            cursor.fetchone()
    except DatabaseError:
        return JsonResponse({"status": "not-ready", "database": "unavailable"}, status=503)
    return JsonResponse({"status": "ready", "database": "connected"})

def metrics(request):
    return HttpResponse(generate_latest(), content_type=CONTENT_TYPE_LATEST)
