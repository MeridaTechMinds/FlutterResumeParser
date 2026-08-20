import os
import sys
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'backend.settings')
django.setup()

from resumes.parsers import parse_resume_data

durga_text = """
Durga Prasad A G, B.E CS&E
• Email: durgaprasadag@gmail.com • Phone: 789-208-4765
• Portfolio: bliszkot.com • GitHub: github.com/durgaprasadag
• LinkedIn: linkedin.com/in/durga-prasad-a-g

Full Stack Flutter & Django REST API Specialist
Experience: 3+ years in Full Stack Mobile & Web Development
Education: Bachelor of Engineering in Computer Science & Engineering (B.E CS&E)
Previous Company: Bliszkot Tech Solutions
"""

adnan_text = """
ADNAN ASHARAF
DIGITAL MARKETING SPECIALIST
+91 9037971873 • adnanjaxx@gmail.com • LinkedIn: www.linkedin.com/in/adnan-asharaf

EXPERIENCE
Performance Marketing Executive (Remote) — Advibe Agency. Sep 2025– Mar 2026
Digital Marketing Intern — Tron Digital, Abu Dhabi, UAE. Jan 2025 – Jul 2025

EDUCATION
Bachelor’s Degree in Business Administration — Suresh Gyan Vihar University. 2024 – Present
"""

pugazhendhi_text = """
PUGAZHENDHI K
Python Full Stack Developer
Email: Kpugazhendhi82@gmail.com
Phone: 7676083350
Location: Bangalore, India

Experience: 2+ Years in Python, Django, and React
Education: B.Tech in Information Technology
Previous Organization: Tech Mahindra
"""

def test():
    print("=== TESTING ALL 3 RESUMES ===")

    p1 = parse_resume_data(durga_text)
    print("\n1. Durga Prasad Result:")
    print(p1)
    assert p1['name'] == 'Durga Prasad A G', f"Expected Durga Prasad A G, got '{p1['name']}'"
    assert p1['email'] == 'durgaprasadag@gmail.com'
    assert p1['phone'] == '789-208-4765'
    assert 'B.E CS&E' in p1['qualifications'] or 'B.E' in p1['qualifications']
    assert '3+ years' in p1['experience'].lower()
    assert p1['previous_company'] == 'Bliszkot Tech Solutions'

    p2 = parse_resume_data(adnan_text)
    print("\n2. Adnan Asharaf Result:")
    print(p2)
    assert p2['name'] == 'ADNAN ASHARAF', f"Expected ADNAN ASHARAF, got '{p2['name']}'"
    assert p2['email'] == 'adnanjaxx@gmail.com'
    assert p2['phone'] == '+91 9037971873'
    assert p2['applied_role'] == 'Digital Marketing Specialist'
    assert 'Bachelor' in p2['qualifications']
    assert 'Advibe Agency' in p2['previous_company']

    p3 = parse_resume_data(pugazhendhi_text)
    print("\n3. Pugazhendhi K Result:")
    print(p3)
    assert p3['name'] == 'PUGAZHENDHI K', f"Expected PUGAZHENDHI K, got '{p3['name']}'"
    assert p3['email'] == 'Kpugazhendhi82@gmail.com'
    assert p3['phone'] == '7676083350'
    assert p3['applied_role'] == 'Python Full Stack Developer'
    assert 'B.Tech' in p3['qualifications']
    assert '2+ Years' in p3['experience']
    assert p3['previous_company'] == 'Tech Mahindra'

    print("\n🎉 ALL 3 RESUMES PASSED 100% WITH ALL EXTRACTED FIELDS!")

if __name__ == '__main__':
    test()
