from django.urls import path
from . import views

urlpatterns = [
    path('products/', views.get_products, name='products'),
    path('products/<str:product_id>/', views.manage_product, name='manage-product'),
    path('stats/total-sales/', views.get_total_sales, name='total-sales'),
    path('stats/sales-by-country/', views.get_sales_by_country_v2, name='sales-by-country'),
    path('stats/sales-by-product/', views.get_sales_by_product_v2, name='sales-by-product'),
    path('stats/sales-by-day/', views.get_sales_by_day_v2, name='sales-by-day'),
    
    # New endpoints for order management
    path('orders/create/', views.create_order, name='create-order'),
    path('orders/count/', views.get_orders_count, name='orders-count'),
    path('orders/all/', views.get_all_orders, name='all-orders'),
    path('orders/user/', views.get_user_orders, name='user-orders'),
    path('orders/update-status/', views.update_order_status, name='update-order-status'),
    
    # Authentication endpoints
    path('auth/register/', views.register_user, name='register-user'),
    path('auth/login/', views.universal_login, name='universal-login'),
    path('auth/admin-register/', views.register_admin, name='register-admin'),
    path('auth/update-profile/', views.update_user_profile, name='update-user-profile'),
    path('auth/verify-otp/', views.verify_otp, name='verify-otp'),
    path('auth/resend-otp/', views.resend_otp, name='resend-otp'),
    
    # Password Reset
    path('auth/forgot-password/', views.forgot_password, name='forgot-password'),
    path('auth/verify-reset-otp/', views.verify_reset_otp, name='verify-reset-otp'),
    path('auth/reset-password/', views.reset_password, name='reset-password'),
    path('auth/delete-account/', views.delete_account, name='delete-account'),
]