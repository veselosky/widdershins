from django.http import HttpResponse


def health_check(request):
    """Bare-bones health check. To be expanded later."""
    return HttpResponse()
