import io
import zipfile
import requests
from reportlab.pdfgen import canvas

def create_sample_pdf(name, email, phone, role):
    buffer = io.BytesIO()
    p = canvas.Canvas(buffer)
    p.drawString(100, 750, f"Email: {email}")
    p.drawString(100, 730, f"Phone: {phone}")
    p.drawString(100, 710, f"Applied Role: {role}")
    p.drawString(100, 690, "Experience: 4 years working with Flutter and Python")
    p.drawString(100, 670, "Qualifications: B.Tech Computer Science")
    p.save()
    buffer.seek(0)
    return buffer.getvalue()

def run_test():
    base_url = "http://localhost:8000/api/resumes/"

    # Test Mode 1: Single PDF
    print("Testing Mode 1: Single PDF upload...")
    pdf1 = create_sample_pdf("Durga Prasad", "durgaprasadag@gmail.com", "7892084765", "Flutter Developer")
    res1 = requests.post(base_url, files={"file": ("durga_resume.pdf", pdf1, "application/pdf")})
    print("Mode 1 Response Status:", res1.status_code)
    print("Mode 1 Candidate Name:", res1.json().get("name"), "| Phone:", res1.json().get("phone"))

    # Test Mode 2: Multiple PDFs
    print("\nTesting Mode 2: Multiple PDFs upload...")
    pdf2 = create_sample_pdf("Rahul Sharma", "rahulsharma@gmail.com", "9876543210", "Backend Engineer")
    pdf3 = create_sample_pdf("Ananya Roy", "ananyaroy@gmail.com", "9123456789", "UI UX Designer")
    
    files_list = [
        ("files", ("rahul_resume.pdf", pdf2, "application/pdf")),
        ("files", ("ananya_resume.pdf", pdf3, "application/pdf")),
    ]
    res2 = requests.post(base_url, files=files_list)
    print("Mode 2 Response Status:", res2.status_code)
    print("Mode 2 Created Count:", len(res2.json()) if isinstance(res2.json(), list) else 1)

    # Test Mode 3: Bulk ZIP Archive
    print("\nTesting Mode 3: Bulk ZIP Archive upload...")
    zip_buffer = io.BytesIO()
    with zipfile.ZipFile(zip_buffer, "w") as zf:
        pdf4 = create_sample_pdf("Siddharth Patel", "siddharthpatel@gmail.com", "+91 9988776655", "Full Stack Developer")
        pdf5 = create_sample_pdf("Pooja Hegde", "poojahegde@gmail.com", "9876123450", "Data Scientist")
        zf.writestr("siddharth.pdf", pdf4)
        zf.writestr("pooja.pdf", pdf5)
    
    zip_buffer.seek(0)
    res3 = requests.post(base_url, files={"file": ("batch_resumes.zip", zip_buffer.getvalue(), "application/zip")})
    print("Mode 3 Response Status:", res3.status_code)
    print("Mode 3 Created Count:", len(res3.json()) if isinstance(res3.json(), list) else 1)
    if isinstance(res3.json(), list):
        for item in res3.json():
            print("  - Candidate:", item.get("name"), "| Role:", item.get("applied_role"), "| Phone:", item.get("phone"))

if __name__ == "__main__":
    run_test()
