from django.shortcuts import render
from models import Reward
from django.http import JsonResponse
from rest_framework.decorators import api_view

# Create your views here.
@api_view(['GET'])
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
        return JsonResponse({'rewards': reward_data}, status=200)
    except Exception as e:
        return JsonResponse({'error': 'Internal Server Error'}, status=500)

@api_view(['POST'])
def redeem_rewards(request):
    pass