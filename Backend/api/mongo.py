from pymongo import MongoClient
from bson import ObjectId
import os

# MongoDB connection
MONGO_URL = os.getenv('MONGO_URL', 'mongodb://localhost:27017')
client = MongoClient(MONGO_URL)
db = client['ecommerceDB']
sales_collection = db['sales']
orders_collection = db['orders']  # New collection for orders
users_collection = db['users']  # Users collection
admins_collection = db['admins']  # Admins collection

def get_sales_collection():
    """Get the sales collection reference"""
    return sales_collection

def get_orders_collection():
    """Get the orders collection reference"""
    return orders_collection

def get_users_collection():
    """Get the users collection reference"""
    return users_collection

def get_admins_collection():
    """Get the admins collection reference"""
    return admins_collection

def test_connection():
    """Test MongoDB connection and return collection info"""
    try:
        # Test the connection
        client.admin.command('ping')
        print("MongoDB connected successfully")
        print("Database name:", db.name)
        print("Sales collection name:", sales_collection.name)
        sales_doc_count = sales_collection.count_documents({})
        print("Sales documents count:", sales_doc_count)
        
        # Show sample document structure if sales collection is not empty
        if sales_doc_count > 0:
            sample_doc = sales_collection.find_one()
            print("Sales sample document keys:", list(sample_doc.keys()) if sample_doc else "None")
        
        # Also check orders collection
        print("Orders collection name:", orders_collection.name)
        orders_doc_count = orders_collection.count_documents({})
        print("Orders documents count:", orders_doc_count)
        
        # Show sample document structure if orders collection is not empty
        if orders_doc_count > 0:
            sample_order = orders_collection.find_one()
            print("Orders sample document keys:", list(sample_order.keys()) if sample_order else "None")
        else:
            print("Orders collection is empty")
        
        # Check users collection
        print("Users collection name:", users_collection.name)
        users_doc_count = users_collection.count_documents({})
        print("Users documents count:", users_doc_count)
        
        # Check admins collection
        print("Admins collection name:", admins_collection.name)
        admins_doc_count = admins_collection.count_documents({})
        print("Admins documents count:", admins_doc_count)
        
        return True
    except Exception as e:
        print(f"MongoDB connection error: {e}")
        return False

# Test connection on import
# test_connection()