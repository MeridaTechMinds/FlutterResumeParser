import os
import sys
import django

# Setup django environment
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'backend.settings')
django.setup()

from resumes.parsers import parse_resume_data

sample_text_resume = """
John Doe
Software Engineer & Flutter Specialist
Email: john.doe.dev@example.com
Phone: +91 9876543210
Date: 2026-08-19

Objective: Looking for a position as a Flutter Developer to create high quality mobile applications.
Experience:
5+ years experience building cross-platform applications with Flutter and Django REST Framework.
"""

def run_test():
    print("--- TESTING DETERMINISTIC REGEX PARSER ENGINE ---")
    from resumes.parsers import parse_email, parse_phone, parse_date, parse_name, parse_applied_role

    email = parse_email(sample_text_resume)
    phone = parse_phone(sample_text_resume)
    date = parse_date(sample_text_resume)
    name = parse_name(sample_text_resume)
    role = parse_applied_role(sample_text_resume)

    print(f"Extracted Name: {name}")
    print(f"Extracted Email: {email}")
    print(f"Extracted Phone: {phone}")
    print(f"Extracted Role: {role}")
    print(f"Extracted Date: {date}")

    assert email == "john.doe.dev@example.com", f"Expected email mismatch: {email}"
    assert "9876543210" in phone, f"Expected phone mismatch: {phone}"
    assert name == "John Doe", f"Expected name mismatch: {name}"
    assert role == "Flutter Developer", f"Expected role mismatch: {role}"
    print("SUCCESS: All Regex deterministic parsing assertions passed!")

if __name__ == "__main__":
    run_test()
