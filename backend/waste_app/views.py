from django.shortcuts import render
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.core.files.storage import default_storage
from .utils import evaluate_waste
from .models import WasteRecord
import tempfile
import base64
import os
from django.core.files.storage import default_storage
from .models import WasteRecord  
from .utils import evaluate_waste, calculate_cleanliness_score


class WasteDetectionView(APIView):
    def post(self, request):
        if 'image' not in request.FILES:
            return Response({"error": "No image uploaded"}, status=status.HTTP_400_BAD_REQUEST)
        
        image_file = request.FILES['image']
        description = request.data.get('description', '')
        latitude = request.data.get('latitude')
        longitude = request.data.get('longitude')

        try:
      
            file_extension = os.path.splitext(image_file.name)[1]
            with tempfile.NamedTemporaryFile(delete=False, suffix=file_extension) as tmp_file:
                for chunk in image_file.chunks():
                    tmp_file.write(chunk)
                tmp_file_path = tmp_file.name
            
            result = evaluate_waste(tmp_file_path)
            
            image_file.seek(0)
            image_blob = image_file.read()
            
            # Create the record
            record = WasteRecord.objects.create(
                image_blob=image_blob,
                description=description,
                metrics=result,
                latitude=latitude,
                longitude=longitude
            )
            
            try:
                os.unlink(tmp_file_path)
            except:
                pass
            
            return Response({
                "id": record.id,
                "description": record.description,
                "metrics": record.metrics,
                "latitude": record.latitude,
                "longitude": record.longitude,
                "created_at": record.created_at
            }, status=status.HTTP_201_CREATED)
            
        except Exception as e:
          
            try:
                if 'tmp_file_path' in locals():
                    os.unlink(tmp_file_path)
            except:
                pass
            
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
        
class WasteRecords(APIView):
    def get(self, request):
        records = WasteRecord.objects.all().order_by('-created_at')
        data = []
        for record in records:
            image_base64 = None
            if record.image_blob:
                image_base64 = base64.b64encode(record.image_blob).decode('utf-8')
            if not record.completed and record.metrics["points"] != 0:
                data.append({
                    "id": record.id,
                    "description": record.description,
                    "metrics": record.metrics,
                    "latitude": record.latitude,
                    "longitude": record.longitude,
                    "created_at": record.created_at,
                    "image": image_base64
                })
        return Response(data, status=status.HTTP_200_OK)

class WasteEvaluate(APIView):
    def post(self, request, id):
        try:
            record = WasteRecord.objects.get(id=id)
        except WasteRecord.DoesNotExist:
            return Response({"error": "Record not found"}, status=status.HTTP_404_NOT_FOUND)

        if 'image' not in request.FILES:
            return Response({"error": "No cleaned image uploaded"}, status=status.HTTP_400_BAD_REQUEST)

        cleaned_image = request.FILES['image']
        temp_path = default_storage.save('temp/' + cleaned_image.name, cleaned_image)
        full_path = default_storage.path(temp_path)

        cleaned_metrics = evaluate_waste(full_path)

        default_storage.delete(temp_path)
        original_metrics = record.metrics

        original_points = original_metrics['points']
        cleaned_points = cleaned_metrics['points']

        
        if cleaned_points >= original_points:
            return Response({
                "id": record.id,
                "alert": "Waste not properly cleaned! Cleaned amount is same or higher."
            }, status=status.HTTP_400_BAD_REQUEST)

        score_percent = calculate_cleanliness_score(original_metrics, cleaned_metrics)

        record.metrics = cleaned_metrics
        record.completed  = True
        record.save()

        return Response({
            "id": record.id,
            "cleaned_metrics": cleaned_metrics,
            "cleanliness_score": score_percent
        }, status=status.HTTP_200_OK)
