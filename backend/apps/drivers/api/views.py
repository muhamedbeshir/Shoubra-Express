"""
Driver API views
"""
from rest_framework import status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from ..serializers import DriverSerializer, DriverLocationSerializer, DriverShiftSerializer, UpdateLocationSerializer
from ..services import driver_go_online, driver_go_offline, update_driver_location, complete_delivery, create_driver
from ..selectors import get_available_drivers, get_driver_shifts, get_driver_by_user
from decimal import Decimal

class DriverProfileView(APIView):
    permission_classes = [IsAuthenticated]
    
    def get(self, request):
        try:
            driver = get_driver_by_user(request.user)
        except Exception:
            return Response({"error": "Driver profile not found"}, status=status.HTTP_404_NOT_FOUND)
        return Response(DriverSerializer(driver).data)

class GoOnlineView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        try:
            driver = get_driver_by_user(request.user)
            driver = driver_go_online(driver)
            return Response(DriverSerializer(driver).data)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class GoOfflineView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        try:
            driver = get_driver_by_user(request.user)
            driver = driver_go_offline(driver)
            return Response(DriverSerializer(driver).data)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class UpdateLocationView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = UpdateLocationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            driver = get_driver_by_user(request.user)
            location = update_driver_location(
                driver,
                serializer.validated_data["latitude"],
                serializer.validated_data["longitude"]
            )
            return Response(DriverLocationSerializer(location).data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class AvailableDriversView(generics.ListAPIView):
    serializer_class = DriverSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        store_id = self.request.query_params.get("store")
        return get_available_drivers(store_id)

class DriverShiftsView(generics.ListAPIView):
    serializer_class = DriverShiftSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        try:
            driver = get_driver_by_user(self.request.user)
            return get_driver_shifts(driver)
        except Exception:
            return DriverShift.objects.none()
