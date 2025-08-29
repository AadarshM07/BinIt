from django.urls import path

from . import views

urlpatterns = [
    path('create_event/', views.create_event, name='create_event'),
    path('register_to_event/', views.register_to_event, name='register_to_event'),
    path('events_list/', views.events_list, name='events_list'),
]