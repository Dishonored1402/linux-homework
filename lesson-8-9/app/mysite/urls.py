from django.http import HttpResponse
from django.urls import path


def index(request):
    return HttpResponse("Django CI/CD pipeline works!")


urlpatterns = [
    path("", index),
]
