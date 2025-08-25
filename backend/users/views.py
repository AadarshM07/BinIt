from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.authtoken.models import Token
from django.contrib.auth import login, logout
from .serializers import UserRegistrationSerializer, UserLoginSerializer, VolunteerSerializer, SponsorSerializer

@api_view(['POST'])
@permission_classes([AllowAny])
def login_volunteer(request):
    serializer = UserLoginSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.validated_data['user']
        
        if user.is_sponsor:
            return Response({
                'error': 'for volunteers yes'
            }, status=status.HTTP_403_FORBIDDEN)
        
        login(request, user)
        token,_ = Token.objects.get_or_create(user=user)
        
        return Response({
            'token': token.key,
            'user': VolunteerSerializer(user).data,
            'message': 'login success'
        }, status=status.HTTP_200_OK)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

@api_view(['POST'])
@permission_classes([AllowAny])
def login_sponsor(request):
    serializer = UserLoginSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.validated_data['user']
        
        if not user.is_sponsor:
            return Response({
                'error': 'only for sponsors'
            }, status=status.HTTP_403_FORBIDDEN)
        
        login(request, user)
        token,_ = Token.objects.get_or_create(user=user)
        
        return Response({'token': token.key, 'user': SponsorSerializer(user).data, 'message': 'login successful'},
            status=status.HTTP_200_OK)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

@api_view(['POST'])
@permission_classes([AllowAny])
def register_volunteer(request):
    serializer = UserRegistrationSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.save()
        token,_ = Token.objects.get_or_create(user=user)
        
        return Response({
            'token': token.key,
            'user': VolunteerSerializer(user).data,
            'message': 'registration successful'
        }, status=status.HTTP_201_CREATED)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

@api_view(['POST'])
@permission_classes([AllowAny])
def register_sponsor(request):
    serializer = UserRegistrationSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.save()
        user.is_sponsor = True
        user.save()
        token,_ = Token.objects.get_or_create(user=user)
        
        return Response({
            'token': token.key,
            'user': SponsorSerializer(user).data,
            'message': 'registration successful'
        }, status=status.HTTP_201_CREATED)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def logout_user(request):
    try:
        request.user.auth_token.delete()
    except:
        pass
    logout(request)
    return Response({'message': 'logged out'}, status=status.HTTP_200_OK)

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_username(request):
    user = request.user
    if user.is_sponsor:
        return Response(SponsorSerializer(user).data, status=status.HTTP_200_OK)
    else:
        return Response(VolunteerSerializer(user).data, status=status.HTTP_200_OK)
