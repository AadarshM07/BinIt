from django.urls import path
from .views import WasteDetectionView

urlpatterns = [
    path('detect/', WasteDetectionView.as_view(), name='detect_waste'),
]
