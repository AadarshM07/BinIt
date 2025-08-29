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
            'name': reward.name,
            'description': reward.description,
            'price': reward.price,
            'cover': reward.cover.url,
            'sponsor': reward.sponsor
            }
            for reward in rewards
        ]
        return JsonResponse({'rewards': reward_data}, 200)
    except Exception as e:
        return JsonResponse({'error': 'Internal Server Error'}, 500)

def redeem_rewards(request):
    pass