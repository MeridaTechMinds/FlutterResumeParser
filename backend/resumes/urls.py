from rest_framework.routers import DefaultRouter

try:
    from resumes.views import ResumeViewSet
except ImportError:
    from .views import ResumeViewSet  # type: ignore

router = DefaultRouter()
router.register(r'resumes', ResumeViewSet, basename='resume')

urlpatterns = router.urls
