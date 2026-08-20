import os
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.http import FileResponse, Http404, HttpResponse

def serve_media_file(request, path):
    """Serve media files with explicit CORS headers for cross-origin Flutter Web/App rendering."""
    file_path = os.path.join(settings.MEDIA_ROOT, path)
    if os.path.exists(file_path):
        response = FileResponse(open(file_path, 'rb'), content_type='application/pdf')
        response['Access-Control-Allow-Origin'] = '*'
        response['Access-Control-Allow-Methods'] = 'GET, OPTIONS'
        response['Access-Control-Allow-Headers'] = '*'
        return response
    raise Http404("Media file not found")

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('resumes.urls')),
    path('media/<path:path>', serve_media_file),
]
