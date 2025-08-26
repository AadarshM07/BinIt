from django.shortcuts import render
import requests
import json
from django.http import JsonResponse
from events.models import Event
from users.models import Users
import random

# Create your views here.
def create_event(request):
    data=json.loads(request)
    if not all(i in data for i in ["name", "sponsored_by", "location"]):
        return JsonResponse({'error': 'Missing required fields'}, 400)
    latitude = data['location']['latitude']
    longitude = data['location']['longitude']
    accuracy = data['location']['accuracy']
    Event.objects.create(
        name=data['name'], 
        sponsored_by=data['sponsored_by'], 
        latitude=latitude, 
        longitude=longitude, 
        accuracy=accuracy,
        start_date=data['start_date'],
        time_period=data['time_period']
    )
    return JsonResponse({'Success': 'Created event'}, 200)

def register_to_event(request):
    data = json.loads(request)
    if not all(i in data for i in ['username', 'event_name']):
        return JsonResponse({'error': 'Missing required fields'}, 400)
    member = Users.objects.get(username = data['username'])
    event = Event.objects.get(name=data['event_name'])
    event.members.add(member)
    event.save()
    return JsonResponse({'Success': 'Registered to event'}, 200)

def events_list():
    events = Event.objects.all()
    if events is None:
        return JsonResponse({'error': 'No events found'}, 404)
    events_data = [
        {
            'title': event.title,
            'latitude': event.latitude,
            'longitude': event.longitude,
            'accuracy': event.accuracy,
            'start_date': event.start_date,
            'end_date': event.end_date,
        } for event in events
    ]
    return JsonResponse({'events': events_data}, 200)

def event_details(request):
    data = json.loads(request)
    event = Event.objects.get(title = data['title'])
    if event is None:
        return JsonResponse({'error': 'Event not found'}, 404)
    event_data = {
            'title': event.title,
            'description': event.description,
            'sponsored_by': [sponsor.name for sponsor in event.sponsored_by.all()],
            'latitude': event.latitude,
            'longitude': event.longitude,
            'accuracy': event.accuracy,
            'start_date': event.start_date,
            'distance': random.randint(1,100)*100,
            'end_date': event.end_date,
            'cover': event.photo.url,
            'members': [member.username for member in event.members.all()]
        }
    return JsonResponse({'events': event_data}, 200)

def event_leaderboard():
    pass