from django.shortcuts import render
import json
from models import Reward
from django.http import JsonResponse

# Create your views here.
def rewards_list():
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

def reward_details(request):
    data = json.loads(request)
    if not all(i in data for i in ['name', 'sponsor']):
        return JsonResponse({'error': 'Missing required fields'}, 400)
    reward = Reward.objects.get(name=data['name'], sponsor=data['sponsor'])
    reward_data = {
        'name': reward.name,
        'description': reward.description,
        'price': reward.price,
        'cover': reward.cover,
        'sponsor': reward.sponsor
    }
    return JsonResponse({'success': reward_data}, 200)

def redeem_rewards(request):
    pass