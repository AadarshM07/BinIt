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