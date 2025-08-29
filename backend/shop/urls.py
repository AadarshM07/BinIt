from django.urls import path
from . import views

urlpatterns = [
    path('rewards-list/', views.rewards_list, name='rewards_list'),
    path('redeem-rewards/', views.redeem_rewards, name='redeem_rewards'),
]