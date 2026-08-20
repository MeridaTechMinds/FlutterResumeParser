import os
import csv
import zipfile
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter
from io import BytesIO
from django.http import HttpResponse
from django.core.files.base import ContentFile
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser

try:
    from resumes.models import Resume
    from resumes.serializers import ResumeSerializer
    from resumes.parsers import parse_resume_data
except ImportError:
    from .models import Resume  # type: ignore
    from .serializers import ResumeSerializer  # type: ignore
    from .parsers import parse_resume_data  # type: ignore


class ResumeViewSet(viewsets.ModelViewSet):
    queryset = Resume.objects.all()
    serializer_class = ResumeSerializer
    parser_classes = (MultiPartParser, FormParser, JSONParser)

    def create(self, request, *args, **kwargs):
        """
        Supports 3 Upload Modes:
        1. Single PDF File Upload ('file')
        2. Multiple PDF Files Upload ('files')
        3. Bulk ZIP Archive Upload (extracts & parses every PDF inside without AI)
        """
        uploaded_files = request.FILES.getlist('files')
        if not uploaded_files and 'file' in request.FILES:
            uploaded_files = [request.FILES['file']]

        if not uploaded_files:
            return super().create(request, *args, **kwargs)

        created_resumes = []

        for uploaded_file in uploaded_files:
            file_name = uploaded_file.name.lower()

            # Handle Mode 3: Bulk ZIP Archive Upload
            if file_name.endswith('.zip'):
                try:
                    file_bytes = uploaded_file.read()
                    with zipfile.ZipFile(BytesIO(file_bytes)) as zf:
                        for member_name in zf.namelist():
                            if member_name.lower().endswith('.pdf') and not member_name.startswith('__MACOSX') and not os.path.basename(member_name).startswith('.'):
                                pdf_bytes = zf.read(member_name)
                                pdf_basename = os.path.basename(member_name) or "resume.pdf"
                                content_file = ContentFile(pdf_bytes, name=pdf_basename)

                                parsed_data = parse_resume_data(pdf_bytes, file_name=pdf_basename)

                                resume = Resume.objects.create(
                                    file=content_file,
                                    name=parsed_data.get('name', 'Candidate Name'),
                                    phone=parsed_data.get('phone', ''),
                                    email=parsed_data.get('email', ''),
                                    applied_role=parsed_data.get('applied_role', 'Software Engineer'),
                                    submission_date=parsed_data.get('submission_date'),
                                    qualifications=parsed_data.get('qualifications', ''),
                                    experience=parsed_data.get('experience', ''),
                                    previous_company=parsed_data.get('previous_company', ''),
                                )
                                created_resumes.append(resume)
                except Exception as e:
                    return Response(
                        {"error": f"Failed to process ZIP archive: {str(e)}"},
                        status=status.HTTP_400_BAD_REQUEST
                    )

            # Handle Mode 1 & 2: Single or Multiple PDF File Upload
            elif file_name.endswith('.pdf'):
                try:
                    file_bytes = uploaded_file.read()
                    parsed_data = parse_resume_data(file_bytes, file_name=uploaded_file.name)

                    uploaded_file.seek(0)
                    resume = Resume.objects.create(
                        file=uploaded_file,
                        name=parsed_data.get('name', 'Candidate Name'),
                        phone=parsed_data.get('phone', ''),
                        email=parsed_data.get('email', ''),
                        applied_role=parsed_data.get('applied_role', 'Software Engineer'),
                        submission_date=parsed_data.get('submission_date'),
                        qualifications=parsed_data.get('qualifications', ''),
                        experience=parsed_data.get('experience', ''),
                        previous_company=parsed_data.get('previous_company', ''),
                    )
                    created_resumes.append(resume)
                except Exception as e:
                    return Response(
                        {"error": f"Failed to process PDF {uploaded_file.name}: {str(e)}"},
                        status=status.HTTP_400_BAD_REQUEST
                    )

        if created_resumes:
            if len(created_resumes) == 1 and len(uploaded_files) == 1 and not uploaded_files[0].name.lower().endswith('.zip'):
                serializer = self.get_serializer(created_resumes[0])
                return Response(serializer.data, status=status.HTTP_201_CREATED)
            
            serializer = self.get_serializer(created_resumes, many=True)
            return Response(serializer.data, status=status.HTTP_201_CREATED)

        return Response(
            {"error": "No valid PDF or ZIP files provided"},
            status=status.HTTP_400_BAD_REQUEST
        )

    def destroy(self, request, *args, **kwargs):
        instance = self.get_object()
        self.perform_destroy(instance)
        return Response(
            {"message": "Resume deleted successfully"},
            status=status.HTTP_204_NO_CONTENT
        )

    @action(detail=False, methods=['delete', 'post'], url_path='bulk_delete')
    def bulk_delete(self, request):
        """
        Bulk delete multiple resumes by IDs
        Payload: {"ids": ["id1", "id2", ...]}
        """
        ids = request.data.get('ids', [])
        if not ids or not isinstance(ids, list):
            return Response(
                {"error": "Please provide a list of resume IDs in 'ids'"},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        resumes_to_delete = Resume.objects.filter(id__in=ids)
        for r in resumes_to_delete:
            if r.file and hasattr(r.file, 'path') and os.path.isfile(r.file.path):
                try:
                    os.remove(r.file.path)
                except Exception:
                    pass

        count = resumes_to_delete.delete()[0]
        return Response(
            {"message": f"Successfully deleted {count} resumes", "deleted_count": count},
            status=status.HTTP_200_OK
        )

    @action(detail=False, methods=['post'], url_path='export_csv')
    def export_csv(self, request):
        """
        Export selected (or all) candidate resumes as CSV file.
        Payload: {"ids": ["id1", "id2"]} (optional)
        """
        ids = request.data.get('ids', [])
        if ids and isinstance(ids, list):
            resumes = Resume.objects.filter(id__in=ids)
        else:
            resumes = Resume.objects.all()

        response = HttpResponse(content_type='text/csv; charset=utf-8')
        response['Content-Disposition'] = 'attachment; filename="candidates_export.csv"'

        writer = csv.writer(response)
        writer.writerow(['ID', 'Name', 'Applied Role', 'Email', 'Phone', 'Submission Date', 'Qualifications', 'Experience', 'Previous Company'])

        for r in resumes:
            writer.writerow([
                str(r.id),
                r.name,
                r.applied_role,
                r.email,
                r.phone,
                str(r.submission_date) if r.submission_date else '',
                r.qualifications,
                r.experience,
                r.previous_company
            ])

        return response

    @action(detail=False, methods=['post'], url_path='export_excel')
    def export_excel(self, request):
        """
        Export selected (or all) candidate resumes as Excel (.xlsx) file with professional auto-alignment & styling.
        Payload: {"ids": ["id1", "id2"]} (optional)
        """
        ids = request.data.get('ids', [])
        if ids and isinstance(ids, list):
            resumes = Resume.objects.filter(id__in=ids)
        else:
            resumes = Resume.objects.all()

        wb = openpyxl.Workbook()
        ws = wb.active
        ws.title = "Candidate Resumes"
        ws.views.sheetView[0].showGridLines = True

        headers = ['ID', 'Name', 'Applied Role', 'Email', 'Phone', 'Submission Date', 'Qualifications', 'Experience', 'Previous Company']
        ws.append(headers)

        # Header Row Styling
        header_font = Font(name='Calibri', size=11, bold=True, color='FFFFFF')
        header_fill = PatternFill(start_color='1F2937', end_color='1F2937', fill_type='solid')
        header_align = Alignment(horizontal='left', vertical='center')

        ws.row_dimensions[1].height = 26

        for col_num in range(1, len(headers) + 1):
            cell = ws.cell(row=1, column=col_num)
            cell.font = header_font
            cell.fill = header_fill
            cell.alignment = header_align

        # Data Rows Styling & Borders
        data_font = Font(name='Calibri', size=10.5, color='111827')
        thin_border = Border(
            left=Side(style='thin', color='E5E7EB'),
            right=Side(style='thin', color='E5E7EB'),
            top=Side(style='thin', color='E5E7EB'),
            bottom=Side(style='thin', color='E5E7EB')
        )

        row_idx = 2
        for r in resumes:
            row_data = [
                str(r.id),
                r.name,
                r.applied_role,
                r.email,
                r.phone,
                str(r.submission_date) if r.submission_date else '',
                r.qualifications,
                r.experience,
                r.previous_company
            ]
            ws.append(row_data)
            ws.row_dimensions[row_idx].height = 22

            # Apply cell styles
            for col_idx, val in enumerate(row_data, 1):
                cell = ws.cell(row=row_idx, column=col_idx)
                cell.font = data_font
                cell.border = thin_border
                
                # Center align ID, Phone, Date; Left align text fields
                if col_idx in [1, 5, 6]:
                    cell.alignment = Alignment(horizontal='center', vertical='center')
                else:
                    cell.alignment = Alignment(horizontal='left', vertical='center')

            row_idx += 1

        # Auto-fit Column Widths cleanly
        for col in ws.columns:
            max_len = 0
            col_letter = get_column_letter(col[0].column)
            for cell in col:
                val_str = str(cell.value or '')
                if len(val_str) > max_len:
                    max_len = len(val_str)
            ws.column_dimensions[col_letter].width = max(max_len + 4, 14)

        stream = BytesIO()
        wb.save(stream)
        stream.seek(0)

        response = HttpResponse(
            stream.getvalue(),
            content_type='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
        )
        response['Content-Disposition'] = 'attachment; filename="candidates_export.xlsx"'
        return response
