import hashlib
import secrets
from datetime import datetime
from api.mongo import get_admins_collection

def create_admin_account():
    # Admin details
    admin_email = "admin@e-poly.ma"
    admin_password = "adminpoly1234"
    admin_name = "Administrateur"
    
    # Generate salt and hash password (same method as in Django views)
    salt = secrets.token_hex(16)
    hashed_password = hashlib.sha256((admin_password + salt).encode()).hexdigest()
    
    # Create admin document
    admin = {
        'name': admin_name,
        'email': admin_email,
        'password': hashed_password,
        'salt': salt,
        'role': 'admin',
        'createdAt': datetime.now()
    }
    
    # Insert into admins collection
    admins_collection = get_admins_collection()
    result = admins_collection.insert_one(admin)
    
    if result.inserted_id:
        print(f"Admin account created successfully!")
        print(f"ID: {result.inserted_id}")
        print(f"Email: {admin_email}")
        print(f"Role: {admin['role']}")
        print(f"Password hash: {hashed_password}")
        print("\nYou can now log in with:")
        print(f"Email: {admin_email}")
        print(f"Password: {admin_password}")
    else:
        print("Failed to create admin account")

if __name__ == "__main__":
    create_admin_account()