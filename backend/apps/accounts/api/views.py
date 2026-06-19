"""
Account API views
"""
from rest_framework import status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import authenticate
from ..serializers import (
    UserSerializer, UserRegistrationSerializer, OTPRequestSerializer,
    OTPVerifySerializer, LoginSerializer, ChangePasswordSerializer
)
from ..services import create_user, generate_otp, verify_phone
from ..models import User, OTP

class RegisterView(APIView):
    """User registration"""
    permission_classes = [AllowAny]
    
    def post(self, request):
        serializer = UserRegistrationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        user = create_user(**serializer.validated_data)
        generate_otp(user, OTP.OTPType.PHONE_VERIFICATION, user.phone)
        
        return Response(
            {
                'user': UserSerializer(user).data,
                'message': 'Registration successful. Please verify your phone.'
            },
            status=status.HTTP_201_CREATED
        )

class LoginView(APIView):
    """User login"""
    permission_classes = [AllowAny]
    
    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        user = authenticate(
            email=serializer.validated_data['email'],
            password=serializer.validated_data['password']
        )
        
        if not user:
            return Response(
                {'error': 'Invalid credentials'},
                status=status.HTTP_401_UNAUTHORIZED
            )
        
        if not user.is_active:
            return Response(
                {'error': 'Account is disabled'},
                status=status.HTTP_403_FORBIDDEN
            )
        
        refresh = RefreshToken.for_user(user)
        
        response = Response({
            'user': UserSerializer(user).data,
            'access': str(refresh.access_token),
        })
        
        response.set_cookie(
            key='refresh_token',
            value=str(refresh),
            httponly=True,
            secure=False,
            samesite='Lax',
            max_age=30 * 24 * 60 * 60
        )
        
        return response

class LogoutView(APIView):
    """User logout"""
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        try:
            refresh_token = request.COOKIES.get('refresh_token')
            if refresh_token:
                token = RefreshToken(refresh_token)
                token.blacklist()
        except Exception:
            pass
        
        response = Response({'message': 'Logged out successfully'})
        response.delete_cookie('refresh_token')
        return response

class RequestOTPView(APIView):
    """Request OTP for phone verification"""
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = OTPRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        phone = serializer.validated_data['phone']
        
        if request.user.phone != phone:
            return Response(
                {'error': 'Phone number does not match user phone'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        generate_otp(request.user, OTP.OTPType.PHONE_VERIFICATION, phone)
        
        return Response(
            {'message': 'OTP sent successfully'},
            status=status.HTTP_200_OK
        )

class VerifyOTPView(APIView):
    """Verify OTP"""
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = OTPVerifySerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        code = serializer.validated_data['code']
        
        try:
            verify_phone(request.user, code)
            return Response(
                {'message': 'Phone verified successfully'},
                status=status.HTTP_200_OK
            )
        except Exception as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST
            )

class UserProfileView(APIView):
    """Get/update user profile"""
    permission_classes = [IsAuthenticated]
    
    def get(self, request):
        serializer = UserSerializer(request.user)
        return Response(serializer.data)
    
    def patch(self, request):
        serializer = UserSerializer(request.user, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)

class ChangePasswordView(APIView):
    """Change password"""
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = ChangePasswordSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        if not request.user.check_password(serializer.validated_data['old_password']):
            return Response(
                {'error': 'Invalid old password'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        request.user.set_password(serializer.validated_data['new_password'])
        request.user.save()
        
        return Response(
            {'message': 'Password changed successfully'},
            status=status.HTTP_200_OK
        )
