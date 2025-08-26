from django.shortcuts import render
import json
from models import Reward
from django.http import JsonResponse

# Create your views here.
def rewards_list():
    try:
        rewards = Reward.objects.all()
        reward_data = [
            {
            "cover": reward.cover,
            "name": reward.name,
            "price": reward.price,
            "sponsor": reward.sponsor,
            }
            for reward in rewards
        ]
        return JsonResponse({'rewards': reward_data}, 200)
    except Exception as e:
        return JsonResponse({'error': 'Internal Server Error'}, 500)

def reward_details(request):
    try:
        data = json.loads(request)
        if not all(i in data for i in ['name', 'sponsor']):
            return JsonResponse({'error': 'Missing required fields'}, 400)
        reward = Reward.objects.get(name=data['name'], sponsor=data['sponsor'])
        reward_data = {
            'name': reward.name,
            'description': reward.description,
            'price': reward.price,
            'cover': reward.photo.url,
            'sponsor': reward.sponsor
        }
        return JsonResponse({'success': reward_data}, 200)
    except Exception as e:
        return JsonResponse({'error': 'Internal server error'}, 500)

def redeem_rewards(request):
    pass