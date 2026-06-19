"""
Addresses API views
"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from ..serializers import AddressSerializer, AddressCreateSerializer
from ..services import create_address, update_address, delete_address, set_default_address, get_user_addresses
from ..selectors import get_address_by_id


class AddressListView(APIView):
    """List and create addresses"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        addresses = get_user_addresses(request.user)
        serializer = AddressSerializer(addresses, many=True)
        return Response(serializer.data)

    def post(self, request):
        serializer = AddressCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        address = create_address(user=request.user, **serializer.validated_data)
        return Response(AddressSerializer(address).data, status=status.HTTP_201_CREATED)


class AddressDetailView(APIView):
    """Get, update or delete an address"""
    permission_classes = [IsAuthenticated]

    def get_object(self, request, address_id):
        try:
            address = get_address_by_id(address_id)
            if address.user != request.user:
                return None
            return address
        except Exception:
            return None

    def get(self, request, address_id):
        address = self.get_object(request, address_id)
        if not address:
            return Response({'error': 'Address not found'}, status=status.HTTP_404_NOT_FOUND)
        return Response(AddressSerializer(address).data)

    def patch(self, request, address_id):
        address = self.get_object(request, address_id)
        if not address:
            return Response({'error': 'Address not found'}, status=status.HTTP_404_NOT_FOUND)
        serializer = AddressCreateSerializer(address, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        address = update_address(address, **serializer.validated_data)
        return Response(AddressSerializer(address).data)

    def delete(self, request, address_id):
        address = self.get_object(request, address_id)
        if not address:
            return Response({'error': 'Address not found'}, status=status.HTTP_404_NOT_FOUND)
        delete_address(address)
        return Response({'message': 'Address deleted successfully'}, status=status.HTTP_200_OK)


class SetDefaultAddressView(APIView):
    """Set an address as default"""
    permission_classes = [IsAuthenticated]

    def post(self, request, address_id):
        try:
            address = get_address_by_id(address_id)
            if address.user != request.user:
                return Response({'error': 'Address not found'}, status=status.HTTP_404_NOT_FOUND)
            address = set_default_address(request.user, address)
            return Response(AddressSerializer(address).data)
        except Exception:
            return Response({'error': 'Address not found'}, status=status.HTTP_404_NOT_FOUND)
