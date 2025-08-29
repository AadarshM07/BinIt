from django.urls import path
from . import views

urlpatterns = [
    path('login/volunteer/', views.login_volunteer, name='login_volunteer'),
    path('login/sponsor/', views.login_sponsor, name='login_sponsor'),
    path('register/volunteer/', views.register_volunteer, name='register_volunteer'),
    path('register/sponsor/', views.register_sponsor, name='register_sponsor'),
    path('logout/', views.logout_user, name='logout'),
    path('username/', views.get_username, name='get_username'),
]
