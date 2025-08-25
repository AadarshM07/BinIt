from django.urls import path
from . import views

urlpatterns = [
    path('api/login/volunteer/', views.login_volunteer, name='login_volunteer'),
    path('api/login/sponsor/', views.login_sponsor, name='login_sponsor'),
    path('api/register/volunteer/', views.register_volunteer, name='register_volunteer'),
    path('api/register/sponsor/', views.register_sponsor, name='register_sponsor'),
    path('api/logout/', views.logout_user, name='logout'),
    path('api/username/', views.get_username, name='get_username'),
]
