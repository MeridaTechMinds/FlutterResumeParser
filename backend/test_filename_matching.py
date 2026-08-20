import sys
from resumes.parsers import parse_name, parse_resume_data

def test_kiranb_filename_parsing():
    sample_text = """KIRAN B
Performance Marketing | Google Ads | Meta Ads | Digital Marketing
kiran.b10903@gmail.com 7676593861 Bengaluru, Karnataka, India
SUMMARY
Performance Marketing fresher with hands-on experience..."""

    print("Test 1: Filename 'ResumeKIRANB.pdf'")
    name1 = parse_name(sample_text, file_name="ResumeKIRANB.pdf")
    print("Parsed Name Result:", repr(name1))

    print("\nTest 2: Filename 'Resume_Kiran_B.pdf'")
    name2 = parse_name(sample_text, file_name="Resume_Kiran_B.pdf")
    print("Parsed Name Result:", repr(name2))

    print("\nTest 3: Filename 'DurgaPrasadAG_Resume.pdf'")
    text_durga = """Durga Prasad A G
Software Engineer
durgaprasadag@gmail.com"""
    name3 = parse_name(text_durga, file_name="DurgaPrasadAG_Resume.pdf")
    print("Parsed Name Result:", repr(name3))

    assert name1 == "KIRAN B", f"Expected 'KIRAN B', got '{name1}'"
    assert name2 == "KIRAN B", f"Expected 'KIRAN B', got '{name2}'"
    print("\nAll Filename Matching Tests Passed Successfully!")

if __name__ == "__main__":
    test_kiranb_filename_parsing()
