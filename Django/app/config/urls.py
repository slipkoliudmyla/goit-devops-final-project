from django.urls import path
from .views import index, health, ready, metrics

urlpatterns = [
    path("", index),
    path("healthz/", health),
    path("readyz/", ready),
    path("metrics/", metrics),
]
