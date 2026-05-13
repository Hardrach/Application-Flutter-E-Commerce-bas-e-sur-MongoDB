from rest_framework.decorators import api_view
from rest_framework.response import Response
from .mongo import get_sales_collection, get_orders_collection, get_users_collection, get_admins_collection
# from images.utils import get_product_image  # Import the function as in your example
from datetime import datetime
import uuid
from bson.objectid import ObjectId
import hashlib

def generate_product_id(name):
    """Generate a stable numeric ID from product name"""
    if not name:
        return 0
    return int(hashlib.sha256(str(name).encode('utf-8')).hexdigest(), 16) % 100000 # Increased range to 100000 to reduce collisions

@api_view(['GET', 'POST'])
def get_products(request):
    collection = get_sales_collection()
    
    if request.method == 'POST':
        try:
            data = request.data
            
            # Validation
            if not data.get('name') and not data.get('title'):
                 return Response({'error': 'Name/Title is required'}, status=400)
                 
            name = data.get('name') or data.get('title')
            description = data.get('description') or name
            
            try:
                price = float(data.get('price', 0))
                quantity = int(data.get('quantity', 0))
            except ValueError:
                return Response({'error': 'Invalid price or quantity'}, status=400)
                
            new_product = {
                "Description": description,
                "name": name,
                "Price": price,
                "Quantity": quantity,
                "Country": data.get('country', 'Unknown'),
                "InvoiceNo": "MANUAL_ADD",
                "StockCode": "MANUAL",
                "InvoiceDate": datetime.now().strftime("%m/%d/%Y %H:%M"),
                "totalSales": 0, # Initial state
            }
            
            result = collection.insert_one(new_product)
            
            if result.inserted_id:
                return Response({
                    'success': True, 
                    'message': 'Product created successfully',
                    'id': str(result.inserted_id)
                }, status=201)
            else:
                return Response({'error': 'Failed to insert product'}, status=500)
                
        except Exception as e:
            print(f"Error creating product: {e}")
            return Response({'error': str(e)}, status=500)

    # Aggregation pipeline to get product data
    pipeline = [
        # Sort by _id desc to get latest entries first
        {
            "$sort": {"_id": -1}
        },
        {
            "$group": {
                "_id": {"$ifNull": ["$name", "$Description"]},  # Group by name first, then Description
                "name": {"$first": "$name"},
                "doc_description": {"$first": "$Description"}, # Capture Description field
                "price": {"$first": "$Price"},  # Use latest price (first found after sort)
                "quantity": {"$sum": "$Quantity"},  # Total quantity sold/stocked
                "country": {"$first": "$Country"},  # Country of latest entry
                "totalSales": {"$sum": 1},  # Total number of sales records
                "totalQuantity": {"$sum": "$Quantity"},  # Total quantity
                "totalRevenue": {"$sum": {"$multiply": ["$Price", "$Quantity"]}}  # Total revenue
            }
        },
        {
            "$match": {
                "_id": {"$ne": None}  # Exclude null descriptions/names
            }
        },
        {
            "$sort": {"totalRevenue": -1}  # Sort by revenue descending
        },

    ]
    
    products = list(collection.aggregate(pipeline))
    
    # Format the products with image URLs following the exact example
    formatted_products = []
    for product in products:
        # Determine Name and Description logic
        # If name is present (New Data), use it as Title. Description is Description.
        # If name is missing (Old Data), Description IS the Title. Description field can be generic or same.
        
        final_name = product.get('name') or product.get('doc_description') or 'Unknown Product'
        final_description = product.get('doc_description') if product.get('name') else 'No detailed description'
        
        # If it's a new product where we wrote to Description but it fell back (edge case), just use what we have.
        if product.get('name') and product.get('doc_description'):
             final_description = product.get('doc_description')
        elif not product.get('name') and product.get('doc_description'):
             # Old data case
             final_description = product.get('country') # Legacy fallback if desired, or just generic
             if not final_description or final_description == 'Unknown':
                 final_description = 'Imported Product'

        # Generate a consistent ID based on the product name
        # product_hash = abs(hash(str(final_name))) % 10000
        product_hash = generate_product_id(final_name)
        
        product_data = {
            "id": product_hash,  # Using stable hash ID
            "name": final_name,
            "description": product.get('doc_description') or final_description, # Send actual description value
            "price": product['price'],
            "quantity": product['quantity'],
            "country": product['country'],
            # "image": get_product_image(product['name'], product_hash),  # As in your example
        }
        formatted_products.append(product_data)
        
        # Clean up the _id field to avoid issues
        product.pop('_id', None)
    
    return Response(formatted_products)

@api_view(['GET'])
def get_total_sales(request):
    """Get total sales statistics from active orders"""
    try:
        collection = get_orders_collection()
        
        pipeline = [
            {
                "$group": {
                    "_id": None,
                    "totalSales": {"$sum": 1},
                    "totalQuantity": {"$sum": "$quantity"},
                    "totalRevenue": {"$sum": "$total_price"}
                }
            }
        ]
        
        result = list(collection.aggregate(pipeline))
        
        if result:
            data = result[0]
            data.pop('_id', None)
            return Response(data)
        else:
            return Response({
                "totalSales": 0,
                "totalQuantity": 0,
                "totalRevenue": 0
            })
    except Exception as e:
        print(f"Error getting total sales: {e}")
        return Response({
            "totalSales": 0,
            "totalQuantity": 0,
            "totalRevenue": 0
        })



@api_view(['POST'])
def create_order(request):
    """Create a new order and store it in the database"""
    try:
        order_data = request.data

        
        # Validate required fields
        required_fields = ['product_id', 'product_name', 'quantity', 'unit_price', 'total_price', 'country']
        for field in required_fields:
            if field not in order_data:
                print(f"Missing required field: {field}")
                return Response({'error': f'Missing required field: {field}'}, status=400)
        
        # Create order document
        order = {
            'order_id': str(uuid.uuid4()),
            'product_id': order_data['product_id'],
            'product_name': order_data['product_name'],
            'quantity': order_data['quantity'],
            'unit_price': order_data['unit_price'],
            'total_price': order_data['total_price'],
            'country': order_data['country'],
            'user_id': order_data.get('user_id'), # Store user_id if provided
            # Store shipping details
            'customer_name': order_data.get('customer_name'),
            'address': order_data.get('address'),
            'city': order_data.get('city'),
            'phone': order_data.get('phone'),
            'created_at': datetime.now(),
            'status': 'pending'  # Changed default status to pending
        }
        
        # Insert into orders collection
        orders_collection = get_orders_collection()
        result = orders_collection.insert_one(order)
        
        if result.inserted_id:

            return Response({
                'success': True,
                'order_id': order['order_id'],
                'message': 'Order created successfully'
            })
        else:
            print("Failed to create order - no inserted_id")
            return Response({'error': 'Failed to create order'}, status=500)
            
    except Exception as e:
        print(f"Error creating order: {str(e)}")  # Error log
        return Response({'error': str(e)}, status=500)

@api_view(['GET'])
def get_sales_by_product_v2(request):
    """Get sales statistics grouped by product from orders collection"""
    try:
        orders_collection = get_orders_collection()
        
        pipeline = [
            {
                "$group": {
                    "_id": "$product_name",
                    "productName": {"$first": "$product_name"},
                    "totalQuantity": {"$sum": "$quantity"},
                    "totalRevenue": {"$sum": "$total_price"}
                }
            },
            {
                "$match": {
                    "_id": {"$ne": None},
                    "productName": {"$ne": None}
                }
            },
            {
                "$sort": {"totalRevenue": -1}
            },
            {
                "$limit": 5  # Top 5 products
            }
        ]
        
        result = list(orders_collection.aggregate(pipeline))
        
        formatted_results = []
        for item in result:
            formatted_item = {
                "name": item['productName'],
                "totalQuantity": item['totalQuantity'],
                "totalRevenue": item['totalRevenue']
            }
            formatted_results.append(formatted_item)
        
        # If no results from orders, return empty array instead of error
        if not formatted_results:
            return Response([])
        
        return Response(formatted_results)
    
    except Exception as e:
        # Return empty array in case of error
        return Response([])

@api_view(['GET'])
def get_sales_by_day_v2(request):
    """Get sales statistics grouped by day from orders collection"""
    try:
        orders_collection = get_orders_collection()
        
        pipeline = [
            {
                "$group": {
                    "_id": {
                        "$dateToString": {"format": "%Y-%m-%d", "date": "$created_at"}
                    },
                    "totalRevenue": {"$sum": "$total_price"},
                    "totalQuantity": {"$sum": "$quantity"},
                    "totalOrders": {"$sum": 1}
                }
            },
            {
                "$sort": {"_id": 1}  # Sort by date ascending
            }
        ]
        
        result = list(orders_collection.aggregate(pipeline))
        
        formatted_results = []
        for item in result:
            formatted_item = {
                "date": item['_id'],
                "totalRevenue": item['totalRevenue'],
                "totalQuantity": item['totalQuantity'],
                "totalOrders": item['totalOrders']
            }
            formatted_results.append(formatted_item)
        
        # If no results from orders, return empty array instead of error
        if not formatted_results:
            return Response([])
        
        return Response(formatted_results)
    
    except Exception as e:
        # Return empty array in case of error
        return Response([])

@api_view(['GET'])
def get_sales_by_country_v2(request):
    """Get sales statistics grouped by country from orders collection"""
    try:
        orders_collection = get_orders_collection()
        
        pipeline = [
            {
                "$group": {
                    "_id": "$country",
                    "country": {"$first": "$country"},
                    "totalRevenue": {"$sum": "$total_price"},
                    "totalQuantity": {"$sum": "$quantity"},
                    "totalOrders": {"$sum": 1}
                }
            },
            {
                "$match": {
                    "_id": {"$ne": None},
                    "country": {"$ne": None}
                }
            },
            {
                "$sort": {"totalQuantity": -1}
            },
            {
                "$limit": 5  # Top 5 countries
            }
        ]
        
        result = list(orders_collection.aggregate(pipeline))
        
        formatted_results = []
        for item in result:
            formatted_item = {
                "country": item['country'],
                "totalRevenue": item['totalRevenue'],
                "totalQuantity": item['totalQuantity'],
                "totalOrders": item['totalOrders']
            }
            formatted_results.append(formatted_item)
        
        # If no results from orders, return empty array instead of error
        if not formatted_results:
            return Response([])
        
        return Response(formatted_results)
    
    except Exception as e:
        # Return empty array in case of error
        return Response([])





@api_view(['GET'])
def get_orders_count(request):
    """Get the total count of orders in the orders collection"""
    try:
        orders_collection = get_orders_collection()
        count = orders_collection.count_documents({})

        
        return Response({
            'total_orders': count
        })
    except Exception as e:
        print(f"Error getting orders count: {str(e)}")
        return Response({'error': str(e)}, status=500)

@api_view(['GET'])
def get_all_orders(request):
    """Get all orders for admin"""
    try:
        orders_collection = get_orders_collection()
        # Sort by created_at desc
        orders = list(orders_collection.find({}).sort('created_at', -1))
        
        for order in orders:
            order['order_id'] = str(order.get('order_id', order.get('_id')))
            order.pop('_id', None)
            
        return Response(orders)
    except Exception as e:
        print(f"Error getting all orders: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['GET'])
def get_user_orders(request):
    """Get orders for a specific user"""
    try:
        user_id = request.query_params.get('user_id')
        if not user_id:
             return Response({'error': 'user_id is required'}, status=400)
             
        orders_collection = get_orders_collection()
        orders = list(orders_collection.find({'user_id': user_id}).sort('created_at', -1))
        
        for order in orders:
             order['order_id'] = str(order.get('order_id', order.get('_id')))
             order.pop('_id', None)
             
        return Response(orders)
    except Exception as e:
        print(f"Error getting user orders: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def update_order_status(request):
    """Update order status"""
    try:
        order_id = request.data.get('order_id')
        new_status = request.data.get('status')
        
        if not order_id or not new_status:
            return Response({'error': 'order_id and status are required'}, status=400)
            
        orders_collection = get_orders_collection()
        result = orders_collection.update_one(
            {'order_id': order_id},
            {'$set': {'status': new_status}}
        )
        
        if result.modified_count > 0:
            return Response({'success': True, 'message': 'Order status updated'})
        else:
            return Response({'error': 'Order not found or status unchanged'}, status=404)
            
    except Exception as e:
        print(f"Error updating order status: {e}")
        return Response({'error': str(e)}, status=500)

# AUTHENTICATION ENDPOINTS
# import hashlib # Removed
# import secrets # Removed
from django.contrib.auth.hashers import make_password, check_password
import jwt
from datetime import datetime, timedelta
import os
from django.conf import settings
from django.core.mail import send_mail
import random

# Secret key for JWT (should be in environment variables)
SECRET_KEY = os.environ.get('JWT_SECRET_KEY', 'your-secret-key-change-in-production')

@api_view(['POST'])
def verify_otp(request):
    """Verify the OTP sent to email"""
    try:
        email = request.data.get('email')
        otp = request.data.get('otp')
        
        if not email or not otp:
            return Response({'error': 'Email and OTP are required'}, status=400)
            
        users_collection = get_users_collection()
        user = users_collection.find_one({'email': email})
        
        if not user:
             return Response({'error': 'User not found'}, status=404)
             
        if user.get('otp') == otp:
            # Clear OTP after successful verification and set verified
            users_collection.update_one(
                {'email': email},
                {
                    '$unset': {'otp': ""},
                    '$set': {'isVerified': True}
                }
            )
            return Response({'success': True, 'message': 'Email verified successfully'})
        else:
            return Response({'error': 'Invalid OTP'}, status=400)
            
    except Exception as e:
        print(f"Error verifying OTP: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def register_user(request):
    """Register a new user"""
    try:
        data = request.data
        
        # Validate required fields
        required_fields = ['name', 'email', 'password']
        for field in required_fields:
            if field not in data:
                return Response({'error': f'Missing required field: {field}'}, status=400)
        
        users_collection = get_users_collection()
        
        # Check if user already exists
        existing_user = users_collection.find_one({'email': data['email']})
        if existing_user:
            return Response({'error': 'User with this email already exists'}, status=409)
        
        # Store hashed password
        hashed_password = make_password(data['password'])
        
        # Generate OTP
        otp = str(random.randint(100000, 999999))
        
        # Create user document
        user = {
            'name': data['name'],
            'email': data['email'],
            'password': hashed_password,
            # 'salt': salt, # Removed salt field
            'role': 'user',
            'createdAt': datetime.now(),
            'isActive': True,
            'isVerified': False,
            'otp': otp
        }
        
        # Insert user
        result = users_collection.insert_one(user)
        
        if result.inserted_id:
            # Generate JWT token
            payload = {
                'user_id': str(result.inserted_id),
                'email': user['email'],
                'role': user['role'],
                'exp': datetime.now() + timedelta(days=7)  # Token expires in 7 days
            }
            token = jwt.encode(payload, SECRET_KEY, algorithm='HS256')
            
            # Return user info without password
            user_response = {
                'id': str(result.inserted_id),
                'name': user['name'],
                'email': user['email'],
                'role': user['role'],
                'createdAt': user['createdAt'],
                'isVerified': False
            }
            
            # Send OTP Email
            try:
                send_mail(
                    'Email Verification Code',
                    f'Hi {user["name"]},\n\nYour verification code is: {otp}',
                    settings.EMAIL_HOST_USER if hasattr(settings, 'EMAIL_HOST_USER') else 'noreply@ecommerce.com',
                    [user['email']],
                    fail_silently=True,
                )
            except Exception as email_error:
                print(f"Error sending OTP email: {email_error}")

            return Response({
                'success': True,
                'user': user_response,
                'token': token,
                'message': 'User registered successfully. Please verify your email.'
            })
        else:
            return Response({'error': 'Failed to register user'}, status=500)
            
    except Exception as e:
        print(f"Error registering user: {str(e)}")
        return Response({'error': str(e)}, status=500)

@api_view(['PUT'])
def update_user_profile(request):
    """Update user profile information (address, phone, etc.)"""
    try:
        data = request.data
        user_id = data.get('user_id')
        
        if not user_id:
             return Response({'error': 'user_id is required'}, status=400)
             
        users_collection = get_users_collection()
        
        update_fields = {}
        allowed_fields = ['address', 'city', 'country', 'phone', 'name', 'email', 'password']
        
        for field in allowed_fields:
            if field in data and data[field]: # Only update if value is provided
                update_fields[field] = data[field]
                
        if not update_fields:
            return Response({'error': 'No fields to update'}, status=400)

        # Handle unique email check if email is being updated
        if 'email' in update_fields:
            current_email = update_fields['email']
            # Check users collection
            existing_user = users_collection.find_one({'email': current_email, '_id': {'$ne': ObjectId(user_id)}})
            if existing_user:
                 return Response({'error': 'Email already in use'}, status=409)
            # Check admins collection
            admins_collection = get_admins_collection()
            existing_admin = admins_collection.find_one({'email': current_email, '_id': {'$ne': ObjectId(user_id)}})
            if existing_admin:
                 return Response({'error': 'Email already in use'}, status=409)

        if 'password' in update_fields:
            old_password = data.get('old_password')
            if not old_password:
                return Response({'error': 'Old password is required to set a new password'}, status=400)
            
            # Verify old password
            # Check users collection first
            current_user = users_collection.find_one({'_id': ObjectId(user_id)})
            if not current_user:
                # Check admins
                admins_collection = get_admins_collection()
                current_user = admins_collection.find_one({'_id': ObjectId(user_id)})
                
            if not current_user:
                return Response({'error': 'User not found'}, status=404)
                
            # Check password (hashed or plain text)
            stored_password = current_user.get('password')
            is_valid = False
            if check_password(old_password, stored_password):
                is_valid = True
            elif stored_password == old_password: # Legacy plain text
                is_valid = True
                
            if not is_valid:
                return Response({'error': 'Incorrect old password'}, status=400)
            
            # Hash the new password
            update_fields['password'] = make_password(data['password'])
            # update_fields['password'] is already set above from data['password'] - REPLACED logic

        result = users_collection.update_one(
            {'_id': ObjectId(user_id)}, 
            {'$set': update_fields}
        )
        
        if result.matched_count == 0:
             # Try Admin collection
             # Try Admin collection
             admins_collection = get_admins_collection()
             admin_result = admins_collection.update_one(
                {'_id': ObjectId(user_id)},
                {'$set': update_fields}
             )
             
             if admin_result.matched_count == 0:
                  return Response({'error': 'User not found'}, status=404)
        
        if 'email' in update_fields:
             try:
                send_mail(
                    'Email Address Updated',
                    f'Hello,\n\nYour email address has been successfully updated to {update_fields["email"]}.',
                    settings.EMAIL_HOST_USER if hasattr(settings, 'EMAIL_HOST_USER') else 'noreply@ecommerce.com',
                    [update_fields['email']],
                    fail_silently=True,
                )
             except Exception as email_error:
                print(f"Error sending update email: {email_error}")

        return Response({'success': True, 'message': 'Profile updated successfully'})
            
    except Exception as e:
        print(f"Error updating profile: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def universal_login(request):
    """Universal login that checks both users and admins collections"""
    try:
        data = request.data
        
        # Validate required fields
        required_fields = ['email', 'password']
        for field in required_fields:
            if field not in data:
                return Response({'error': f'Missing required field: {field}'}, status=400)
        
        # First, check in admins collection
        admins_collection = get_admins_collection()
        admin = admins_collection.find_one({'email': data['email']})
        
        # Verify admin password (hashed or plain)
        if admin:
            if check_password(data['password'], admin['password']):
                is_valid_admin = True
            elif admin['password'] == data['password']:
                # Migration: Update to hashed password
                admins_collection.update_one(
                    {'_id': admin['_id']}, 
                    {'$set': {'password': make_password(data['password'])}}
                )
                is_valid_admin = True
            else:
                is_valid_admin = False
                
        if admin and is_valid_admin:
            # Admin login successful
            # Generate JWT token
            payload = {
                'user_id': str(admin['_id']),
                'email': admin['email'],
                'role': admin['role'],
                'exp': datetime.now() + timedelta(days=7)  # Token expires in 7 days
            }
            token = jwt.encode(payload, SECRET_KEY, algorithm='HS256')
            
            # Return admin info
            admin_response = {
                'id': str(admin['_id']),
                'name': admin['name'],
                'email': admin['email'],
                'role': admin['role'],
                'createdAt': admin['createdAt'],
                'address': admin.get('address', ''),
                'city': admin.get('city', ''),
                'country': admin.get('country', ''),
                'phone': admin.get('phone', '')
            }
            
            return Response({
                'success': True,
                'user': admin_response,
                'token': token,
                'role': 'admin',
                'message': 'Admin login successful'
            })
        
        # If not admin, check in users collection
        users_collection = get_users_collection()
        user = users_collection.find_one({'email': data['email']})
        
        # Verify user password (hashed or plain)
        if user:
            if check_password(data['password'], user['password']):
                is_valid_user = True
            elif user['password'] == data['password']:
                # Migration: Update to hashed password
                users_collection.update_one(
                    {'_id': user['_id']}, 
                    {'$set': {'password': make_password(data['password'])}}
                )
                is_valid_user = True
            else:
                is_valid_user = False
        
        if user and is_valid_user:
            # Check if user is active
            if not user.get('isActive', True):
                return Response({'error': 'Account is deactivated'}, status=401)
            
            # User login successful
            # Generate JWT token
            payload = {
                'user_id': str(user['_id']),
                'email': user['email'],
                'role': user['role'],
                'exp': datetime.now() + timedelta(days=7)  # Token expires in 7 days
            }
            token = jwt.encode(payload, SECRET_KEY, algorithm='HS256')
            
            # Return user info
            user_response = {
                'id': str(user['_id']),
                'name': user['name'],
                'email': user['email'],
                'role': user['role'],
                'createdAt': user['createdAt'],
                'isVerified': user.get('isVerified', False), # Return verification status
                'address': user.get('address', ''),
                'city': user.get('city', ''),
                'country': user.get('country', ''),
                'phone': user.get('phone', '')
            }
            
            return Response({
                'success': True,
                'user': user_response,
                'token': token,
                'role': 'user',
                'message': 'User login successful'
            })
        
        # If neither admin nor user found with correct credentials
        return Response({'error': 'Invalid email or password'}, status=401)
        
    except Exception as e:
        print(f"Error during login: {str(e)}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def resend_otp(request):
    """Resend OTP to user's email"""
    try:
        email = request.data.get('email')
        
        if not email:
            return Response({'error': 'Email is required'}, status=400)
            
        users_collection = get_users_collection()
        user = users_collection.find_one({'email': email})
        
        if not user:
             return Response({'error': 'User not found'}, status=404)
        
        if user.get('isVerified', False):
             return Response({'message': 'User is already verified', 'success': True})

        # Generate new OTP
        otp = str(random.randint(100000, 999999))
        
        # Update user with new OTP
        users_collection.update_one(
            {'email': email},
            {'$set': {'otp': otp}}
        )
        
        # Send OTP Email
        try:
            send_mail(
                'New Email Verification Code',
                f'Hi {user["name"]},\n\nYour new verification code is: {otp}',
                settings.EMAIL_HOST_USER if hasattr(settings, 'EMAIL_HOST_USER') else 'noreply@ecommerce.com',
                [user['email']],
                fail_silently=True,
            )
            return Response({'success': True, 'message': 'Verification code resent successfully'})
        except Exception as email_error:
            print(f"Error sending OTP email: {email_error}")
            return Response({'error': 'Failed to send email'}, status=500)
            
    except Exception as e:
        print(f"Error resending OTP: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def register_admin(request):
    """Register a new admin"""
    try:
        data = request.data
        
        # Validate required fields
        required_fields = ['name', 'email', 'password']  # Updated fields
        for field in required_fields:
            if field not in data:
                return Response({'error': f'Missing required field: {field}'}, status=400)
        
        admins_collection = get_admins_collection()
        
        # Check if admin already exists
        existing_admin = admins_collection.find_one({'email': data['email']})
        if existing_admin:
            return Response({'error': 'Admin with this email already exists'}, status=409)
        
        # Store hashed password
        hashed_password = make_password(data['password'])
        
        # Create admin document
        admin = {
            'name': data['name'],
            'email': data['email'],
            'password': hashed_password,
            # 'salt': salt, # Removed salt
            'role': 'admin',
            'createdAt': datetime.now()
        }
        
        # Insert admin
        result = admins_collection.insert_one(admin)
        
        if result.inserted_id:
            # Generate JWT token
            payload = {
                'admin_id': str(result.inserted_id),
                'email': admin['email'],
                'role': admin['role'],
                'exp': datetime.now() + timedelta(days=7)  # Token expires in 7 days
            }
            token = jwt.encode(payload, SECRET_KEY, algorithm='HS256')
            
            # Return admin info without password
            admin_response = {
                'id': str(result.inserted_id),
                'name': admin['name'],
                'email': admin['email'],
                'role': admin['role'],
                'createdAt': admin['createdAt']
            }
            return Response({
                'success': True,
                'admin': admin_response,
                'token': token,
                'message': 'Admin registered successfully'
            })
        else:
            return Response({'error': 'Failed to register admin'}, status=500)
            
    except Exception as e:
        print(f"Error registering admin: {str(e)}")
        return Response({'error': str(e)}, status=500)

def update_product(request, product_id):
    """Update an existing product"""
    try:
        collection = get_sales_collection()
        data = request.data
        
        # We expect the frontend to send the 'title' which maps to 'name' in our DB
        product_name = data.get('title')
        if not product_name:
            return Response({'error': 'Product name (title) is required for update'}, status=400)
            
        update_fields = {}
        if 'price' in data:
            try:
                update_fields['Price'] = float(data['price'])
            except:
                pass
                
        if 'quantity' in data:
             try:
                update_fields['Quantity'] = int(data['quantity'])
             except:
                pass
        
        # Add support for updating Description and Country
        if 'description' in data:
            update_fields['Description'] = data['description']
            
        if 'country' in data:
            update_fields['Country'] = data['country']
            
        if not update_fields:
             return Response({'error': 'No fields to update'}, status=400)

        # Update by Name (New Data) OR Description (Old Data)
        # We try to update where 'name' is product_name OR 'Description' is product_name
        
        # Try updating by name first (New Schema)
        result = collection.update_many(
            {'name': product_name},
            {'$set': update_fields}
        )
        
        if result.modified_count == 0:
             # Try updating by Description (Old Schema or where Description=Title)
             result = collection.update_many(
                {'Description': product_name},
                 {'$set': update_fields}
             )
        
        if result.matched_count > 0: # Check matched, not just modified (in case values were same)
            return Response({'success': True, 'message': f'Updated {result.matched_count} records'})
        else:
            return Response({'error': 'Product not found'}, status=404)

    except Exception as e:
        print(f"Error updating product: {e}")
        return Response({'error': str(e)}, status=500)

def delete_product(request, product_id):
    """Delete a product"""
    try:
        collection = get_sales_collection()
        
        # We try to identify the product to delete.
        # Since we use a hash ID in the UI, we need to find the name from the hash 
        # OR rely on the frontend passing the name in a way we can use.
        
        # Strategy: Iterate distinct names, check hash. 
        # This is inefficient but necessary given the current ID strategy.
        target_name = None
        
        try:
             target_hash = int(product_id)
             # Get ALL distinct names + descriptions to check against
             # Ideally we should optimize this, but for now:
             distinct_names = collection.distinct('name')
             distinct_descriptions = collection.distinct('Description')
             
             # Merge unique possible names
             potential_names = set(filter(None, distinct_names + distinct_descriptions))
             
             for name in potential_names:
                 if generate_product_id(name) == target_hash:
                     target_name = name
                     break
                     
             # Fallback: check against original chaotic hash? No, we moved to stable.
        except:
             # If not an int, maybe it's the name directly?
             target_name = product_id
             
        if not target_name:
            return Response({'error': 'Product not found by ID'}, status=404)
            
        # Delete by Name OR Description
        result = collection.delete_many({
            '$or': [
                {'Description': target_name},
                {'name': target_name}
            ]
        })
        
        if result.deleted_count > 0:
            return Response({'success': True, 'message': f'Deleted {result.deleted_count} records'})
        else:
             return Response({'error': 'Product not found'}, status=404)

    except Exception as e:
        print(f"Error deleting product: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['PUT', 'DELETE'])
def manage_product(request, product_id):
    """Dispatch to correct view based on method"""
    if request.method == 'PUT':
        return update_product(request, product_id)
    elif request.method == 'DELETE':
        return delete_product(request, product_id)

@api_view(['POST'])
def forgot_password(request):
    """Initiate password reset by sending OTP"""
    try:
        email = request.data.get('email')
        if not email:
            return Response({'error': 'Email is required'}, status=400)
            
        users_collection = get_users_collection()
        user = users_collection.find_one({'email': email})
        
        # Check admins if not found in users
        if not user:
            admins_collection = get_admins_collection()
            user = admins_collection.find_one({'email': email})
            collection = admins_collection
        else:
            collection = users_collection
            
        if not user:
            return Response({'error': 'User not found'}, status=404)
            
        # Generate OTP
        otp = str(random.randint(100000, 999999))
        
        # Store OTP in user document
        collection.update_one(
            {'_id': user['_id']},
            {'$set': {'reset_otp': otp}}
        )
        
        # Send Email
        try:
            send_mail(
                'Password Reset Code',
                f'Hello,\n\nYour password reset code is: {otp}\n\nUse this code to reset your password.',
                settings.EMAIL_HOST_USER if hasattr(settings, 'EMAIL_HOST_USER') else 'noreply@ecommerce.com',
                [email],
                fail_silently=True,
            )
        except Exception as email_error:
            print(f"Error sending reset email: {email_error}")
            return Response({'error': 'Failed to send reset email'}, status=500)
            
        return Response({'success': True, 'message': 'Reset code sent to your email'})
        
    except Exception as e:
        print(f"Error in forgot_password: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def verify_reset_otp(request):
    """Verify the OTP for password reset"""
    try:
        email = request.data.get('email')
        otp = request.data.get('otp')
        
        if not email or not otp:
            return Response({'error': 'Email and OTP are required'}, status=400)
            
        users_collection = get_users_collection()
        user = users_collection.find_one({'email': email})
        
        # Check admins if not found in users
        if not user:
            admins_collection = get_admins_collection()
            user = admins_collection.find_one({'email': email})
        
        if not user:
            return Response({'error': 'User not found'}, status=404)
            
        if user.get('reset_otp') == otp:
            return Response({'success': True, 'message': 'Code verified', 'reset_token': otp})
        else:
            return Response({'error': 'Invalid code'}, status=400)
            
    except Exception as e:
        print(f"Error verifying reset OTP: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def reset_password(request):
    """Set new password"""
    try:
        email = request.data.get('email')
        otp = request.data.get('otp')
        new_password = request.data.get('new_password')
        
        if not email or not otp or not new_password:
            return Response({'error': 'Email, OTP, and new password are required'}, status=400)
            
        users_collection = get_users_collection()
        user = users_collection.find_one({'email': email})
        collection = users_collection
        
        if not user:
            admins_collection = get_admins_collection()
            user = admins_collection.find_one({'email': email})
            collection = admins_collection
            
        if not user:
             return Response({'error': 'User not found'}, status=404)
             
        # Verify OTP matches what's in DB
        if user.get('reset_otp') != otp:
             return Response({'error': 'Invalid or expired reset session'}, status=400)
             
        # Hash new password
        hashed_password = make_password(new_password)
        
        # Update password and remove reset_otp
        collection.update_one(
            {'_id': user['_id']},
            {
                '$set': {'password': hashed_password},
                '$unset': {'reset_otp': ""}
            }
        )
        
        return Response({'success': True, 'message': 'Password reset successfully'})
        
    except Exception as e:
        print(f"Error resetting password: {e}")
        return Response({'error': str(e)}, status=500)

@api_view(['POST'])
def delete_account(request):
    """Delete user account and all associated data"""
    try:
        user_id = request.data.get('user_id')
        
        if not user_id:
             return Response({'error': 'user_id is required'}, status=400)
             
        users_collection = get_users_collection()
        orders_collection = get_orders_collection()
        
        # Check if user exists
        user = users_collection.find_one({'_id': ObjectId(user_id)})
        
        if not user:
            admins_collection = get_admins_collection()
            user = admins_collection.find_one({'_id': ObjectId(user_id)})
            collection = admins_collection
        else:
            collection = users_collection
            
        if not user:
            return Response({'error': 'User not found'}, status=404)
            
        # Delete orders associated with user
        delete_orders_result = orders_collection.delete_many({
            'user_id': user_id
        })
        
        # Delete the user
        delete_user_result = collection.delete_one({'_id': ObjectId(user_id)})
        
        if delete_user_result.deleted_count > 0:
            return Response({
                'success': True, 
                'message': 'Account and all associated data deleted successfully',
                'deleted_orders': delete_orders_result.deleted_count
            })
        else:
             return Response({'error': 'Failed to delete user'}, status=500)
             
    except Exception as e:
        print(f"Error deleting account: {e}")
        return Response({'error': str(e)}, status=500)
