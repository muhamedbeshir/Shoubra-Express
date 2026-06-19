"""
Store API views
"""
from rest_framework import status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, IsAdminUser
from rest_framework import generics
from ..serializers import StoreSerializer, StoreListSerializer, StoreEmployeeSerializer
from ..services import create_store, add_employee_to_store
from ..selectors import get_active_stores, get_store_by_id
from ..models import Store, StoreEmployee
from core.permissions import IsAdmin, IsStoreEmployee

class StoreListView(generics.ListAPIView):
    """List active stores"""
    serializer_class = StoreListSerializer
    permission_classes = []
    
    def get_queryset(self):
        return get_active_stores()

class StoreDetailView(generics.RetrieveAPIView):
    """Get store details"""
    serializer_class = StoreSerializer
    permission_classes = []
    lookup_field = 'id'
    lookup_url_kwarg = 'store_id'
    
    def get_queryset(self):
        return get_active_stores()

class StoreCreateView(APIView):
    """Create a new store (admin only)"""
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def post(self, request):
        serializer = StoreSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        store = create_store(**serializer.validated_data)
        
        return Response(
            StoreSerializer(store).data,
            status=status.HTTP_201_CREATED
        )

class StoreUpdateView(APIView):
    """Update store"""
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def patch(self, request, store_id):
        try:
            store = get_store_by_id(store_id)
        except Store.DoesNotExist:
            return Response(
                {'error': 'Store not found'},
                status=status.HTTP_404_NOT_FOUND
            )
        
        serializer = StoreSerializer(store, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        
        for key, value in serializer.validated_data.items():
            setattr(store, key, value)
        store.save()
        
        return Response(StoreSerializer(store).data)

class StoreEmployeesView(APIView):
    """Manage store employees"""
    permission_classes = [IsAuthenticated]
    
    def get(self, request, store_id):
        try:
            store = get_store_by_id(store_id)
        except Store.DoesNotExist:
            return Response(
                {'error': 'Store not found'},
                status=status.HTTP_404_NOT_FOUND
            )
        
        employees = store.employees.filter(is_active=True)
        serializer = StoreEmployeeSerializer(employees, many=True)
        return Response(serializer.data)
    
    def post(self, request, store_id):
        try:
            store = get_store_by_id(store_id)
        except Store.DoesNotExist:
            return Response(
                {'error': 'Store not found'},
                status=status.HTTP_404_NOT_FOUND
            )
        
        serializer = StoreEmployeeSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        user_id = serializer.validated_data['user_id']
        role = serializer.validated_data.get('role', StoreEmployee.Role.PICKER)
        
        from apps.accounts.models import User
        try:
            user = User.objects.get(id=user_id)
        except User.DoesNotExist:
            return Response(
                {'error': 'User not found'},
                status=status.HTTP_404_NOT_FOUND
            )
        
        employee = add_employee_to_store(user, store, role)
        
        return Response(
            StoreEmployeeSerializer(employee).data,
            status=status.HTTP_201_CREATED
        )
