from django.urls import path
from .views import WasteDetectionView
from .views import WasteRecords
from .views import WasteEvaluate

urlpatterns = [
    path('detect/', WasteDetectionView.as_view(), name='detect_waste'),
    path('waste-records/', WasteRecords.as_view(), name='waste_records'),
    path('waste-evaluate/<int:id>/', WasteEvaluate.as_view(), name='waste_evaluate'),
]
