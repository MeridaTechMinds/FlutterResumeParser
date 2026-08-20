import re

durga_prasad_text = """
Durga Prasad A G, B.E CS&E
• Email: durgaprasadag@gmail.com • Phone: 789-208-4765
• Portfolio: bliszkot.com • GitHub: github.com/durgaprasadag
• LinkedIn: linkedin.com/in/durga-prasad-a-g

Flutter, Dart, Provider, Django REST API, Linux, Git, & Channel Performance
Experience: 3+ years in Full Stack Mobile & Web Development
Education: Bachelor of Engineering in Computer Science & Engineering (B.E CS&E)
Previous Company: Bliszkot Tech Solutions
"""

def test():
    email = "durgaprasadag@gmail.com"
    prefix = email.split('@')[0].lower()
    clean_prefix = re.sub(r'[^a-zA-Z]', '', prefix)
    print("Clean email prefix:", clean_prefix)

    lines = [l.strip() for l in durga_prasad_text.split('\n') if l.strip()]
    for line in lines[:5]:
        # Strip qualification suffixes
        line_clean = re.sub(r',?\s*(?:B\.E\.?|B\.Tech|M\.Tech|CS&E|CSE|BSc|MSc|MBA|Ph\.D).*$', '', line, flags=re.IGNORECASE).strip()
        line_letters = re.sub(r'[^a-zA-Z]', '', line_clean).lower()
        print(f"Line: '{line}' -> Cleaned: '{line_clean}' -> Letters: '{line_letters}'")
        
        # Letter match ratio
        if clean_prefix and line_letters:
            # Check overlap
            common_chars = sum(1 for c in set(clean_prefix) if c in set(line_letters))
            ratio = common_chars / max(len(set(clean_prefix)), 1)
            print(f"  Overlap ratio with prefix '{clean_prefix}': {ratio:.2f}")

if __name__ == '__main__':
    test()
