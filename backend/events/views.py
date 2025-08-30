from django.shortcuts import render
import json
from django.http import JsonResponse
from events.models import Event
from users.models import CustomUser
import random
from rest_framework.decorators import api_view

# Create your views here.
@api_view(['POST'])
def create_event(request):
    try:
        data=json.loads(request)
        if not all(i in data for i in ["title", "sponsored_by", "location", "description", "start_date", "end_date", "cover"]):
            return JsonResponse({'error': 'Missing required fields'}, status=400)
        latitude = data['location']['latitude']
        longitude = data['location']['longitude']
        accuracy = data['location']['accuracy']
        cover = request.FILES.get("cover")
        Event.objects.create(
            title=data['title'], 
            description=data['description'],
            cover=cover,
            sponsored_by=data['sponsored_by'], 
            latitude=latitude, 
            longitude=longitude, 
            accuracy=accuracy,
            start_date=data['start_date'],
            end_data=data['end_data']
        )
        return JsonResponse({'Success': 'Created event'}, status=200)
    except Exception as e:
        return JsonResponse({'error': 'Internal Server Error'}, status=500)

@api_view(['POST'])
def register_to_event(request):
    try:
        data = json.loads(request)
        if not all(i in data for i in ['username', 'event_name']):
            return JsonResponse({'error': 'Missing required fields'}, status=400)
        member = CustomUser.objects.get(username = data['username'])
        event = Event.objects.get(name=data['event_name'])
        event.members.add(member)
        event.save()
        return JsonResponse({'Success': 'Registered to event'}, status=200)
    except Exception as e:
        return JsonResponse({'error': 'Internal Server Error'}, status=500)

@api_view(['GET'])
def events_list():
    try:
        events = Event.objects.all()
        if events is None:
            return JsonResponse({'error': 'No events found'}, status=404)
        events_data = [
            {
                'title': event.title,
                'description': event.description,
                'sponsored_by': event.sponsored_by.name,
                'cover_url': event.cover.url,
                'distance': random.randint(1,100)*100,
                'latitude': event.latitude,
                'longitude': event.longitude,
                'accuracy': event.accuracy,
                'start_date': event.start_date,
                'end_date': event.end_date,
            } for event in events
        ]
        return JsonResponse({'events': events_data}, status=200)
    except Exception as e:
        return JsonResponse({'error': 'Internal Server Error'}, status=500)