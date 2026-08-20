import requests

def test_bulk_delete():
    base_url = "http://localhost:8000/api/resumes/"

    # Fetch initial resumes
    r = requests.get(base_url)
    print("Initial resumes count:", len(r.json()))

    # Create 3 dummy resumes via single upload test
    created_ids = []
    for i in range(3):
        res = requests.post(base_url, files={"file": (f"test_{i}.pdf", b"%PDF-1.4 dummy", "application/pdf")})
        if res.status_code == 201:
            created_ids.append(res.json().get("id"))
    
    print(f"Created 3 test resumes with IDs: {created_ids}")

    # Test Bulk Delete for the first 2 IDs
    to_delete = created_ids[:2]
    del_res = requests.post(f"{base_url}bulk_delete/", json={"ids": to_delete})
    print("Bulk Delete Response Status:", del_res.status_code)
    print("Bulk Delete Response Data:", del_res.json())

    # Check final count
    r_final = requests.get(base_url)
    print("Final resumes count:", len(r_final.json()))

    # Cleanup remaining 1
    if created_ids[2:]:
        requests.post(f"{base_url}bulk_delete/", json={"ids": created_ids[2:]})
        print("Cleaned up remaining test resume.")

if __name__ == "__main__":
    test_bulk_delete()
