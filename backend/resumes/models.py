import uuid
import os
from django.db import models

def resume_file_path(instance, filename):
    ext = filename.split('.')[-1]
    filename = f"{uuid.uuid4()}.{ext}"
    return os.path.join('resumes', filename)

class Resume(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    file = models.FileField(upload_to=resume_file_path)
    name = models.CharField(max_length=255, blank=True, default='')
    phone = models.CharField(max_length=50, blank=True, default='')
    email = models.CharField(max_length=255, blank=True, default='')
    applied_role = models.CharField(max_length=255, blank=True, default='')
    submission_date = models.DateField(null=True, blank=True)
    qualifications = models.CharField(max_length=255, blank=True, default='')
    experience = models.CharField(max_length=255, blank=True, default='')
    previous_company = models.CharField(max_length=255, blank=True, default='')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.name or 'Unknown'} - {self.applied_role or 'No Role'}"

    def delete(self, *args, **kwargs):
        if self.file and os.path.isfile(self.file.path):
            try:
                os.remove(self.file.path)
            except Exception:
                pass
        super().delete(*args, **kwargs)
