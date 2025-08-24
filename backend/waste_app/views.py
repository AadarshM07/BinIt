from django.shortcuts import render
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.core.files.storage import default_storage
from .utils import evaluate_waste

class WasteDetectionView(APIView):
    def post(self, request):
        if 'image' not in request.FILES:
            return Response({"error": "No image uploaded"}, status=status.HTTP_400_BAD_REQUEST)
        
        image = request.FILES['image']
        path = default_storage.save('uploads/'+image.name, image)

        result = evaluate_waste(default_storage.path(path))
        return Response(result)


# Create your views here.
