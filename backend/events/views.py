from django.shortcuts import render
import requests
import json
from django.http import JsonResponse
from events.models import Event
from users.models import Users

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
    event_data = [
        {
            'name': event.name,
            'sponsored_by': [sponsor.name for sponsor in event.sponsored_by.all()],
            'latitude': event.latitude,
            'longitude': event.longitude,
            'start_date': event.start_date,
            'time_period': event.time_period,
            'members': [member.username for member in event.members.all()]
        } for event in events
    ]
    return JsonResponse({'events': list(events.values())}, 200)

def event_leaderboard():
    pass