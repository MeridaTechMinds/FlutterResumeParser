import os
from rest_framework import serializers

try:
    from resumes.models import Resume
    from resumes.parsers import parse_resume_data
except ImportError:
    from .models import Resume  # type: ignore
    from .parsers import parse_resume_data  # type: ignore

class ResumeSerializer(serializers.ModelSerializer):
    file_url = serializers.SerializerMethodField()

    class Meta:
        model = Resume
        fields = [
            'id',
            'file',
            'file_url',
            'name',
            'phone',
            'email',
            'applied_role',
            'submission_date',
            'qualifications',
            'experience',
            'previous_company',
            'created_at',
            'updated_at',
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']

    def get_file_url(self, obj):
        request = self.context.get('request')
        if obj.file:
            if request is not None:
                return request.build_absolute_uri(obj.file.url)
            return obj.file.url
        return ""

    def create(self, validated_data):
        uploaded_file = validated_data.get('file')
        
        # Parse PDF file automatically if uploaded
        if uploaded_file:
            if hasattr(uploaded_file, 'seek'):
                uploaded_file.seek(0)
            file_bytes = uploaded_file.read()
            if hasattr(uploaded_file, 'seek'):
                uploaded_file.seek(0)

            file_name = getattr(uploaded_file, 'name', None)
            parsed_data = parse_resume_data(file_bytes, file_name=file_name)

            validated_data['name'] = parsed_data.get('name', 'Candidate Name')
            validated_data['phone'] = parsed_data.get('phone', '')
            validated_data['email'] = parsed_data.get('email', '')
            validated_data['applied_role'] = parsed_data.get('applied_role', 'Software Engineer')
            validated_data['submission_date'] = parsed_data.get('submission_date')
            validated_data['qualifications'] = parsed_data.get('qualifications', '')
            validated_data['experience'] = parsed_data.get('experience', '')
            validated_data['previous_company'] = parsed_data.get('previous_company', '')

        return super().create(validated_data)

    def update(self, instance, validated_data):
        uploaded_file = validated_data.get('file')
        
        # Re-parse if a new PDF file is uploaded during update/replacement
        if uploaded_file and uploaded_file != instance.file:
            if instance.file and hasattr(instance.file, 'path'):
                if os.path.isfile(instance.file.path):
                    try:
                        os.remove(instance.file.path)
                    except Exception:
                        pass
                        
            if hasattr(uploaded_file, 'seek'):
                uploaded_file.seek(0)
            file_bytes = uploaded_file.read()
            if hasattr(uploaded_file, 'seek'):
                uploaded_file.seek(0)

            file_name = getattr(uploaded_file, 'name', None)
            parsed_data = parse_resume_data(file_bytes, file_name=file_name)

            validated_data['name'] = parsed_data.get('name', instance.name)
            validated_data['phone'] = parsed_data.get('phone', instance.phone)
            validated_data['email'] = parsed_data.get('email', instance.email)
            validated_data['applied_role'] = parsed_data.get('applied_role', instance.applied_role)
            validated_data['submission_date'] = parsed_data.get('submission_date', instance.submission_date)
            validated_data['qualifications'] = parsed_data.get('qualifications', instance.qualifications)
            validated_data['experience'] = parsed_data.get('experience', instance.experience)
            validated_data['previous_company'] = parsed_data.get('previous_company', instance.previous_company)

        return super().update(instance, validated_data)
