"""
Saved Lists API views
"""
from rest_framework import generics, permissions, status
from rest_framework.views import APIView
from rest_framework.response import Response
from ..models import SavedList
from ..serializers import (
    SavedListSerializer, SavedListCreateSerializer, AddItemSerializer,
    FrequentItemSerializer, ReorderListSerializer,
)
from ..services import (
    create_list, add_item_to_list, remove_item_from_list,
    reorder_list, record_frequent_purchase,
)
from ..selectors import (
    get_user_lists, get_list_by_id, get_frequent_items,
    get_smart_reorder_suggestions,
)


class SavedListListView(generics.ListAPIView):
    """List all saved lists for the current user"""
    serializer_class = SavedListSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return get_user_lists(self.request.user)


class SavedListCreateView(APIView):
    """Create a new saved list"""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = SavedListCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        saved_list = create_list(
            user=request.user,
            name=serializer.validated_data['name'],
            name_ar=serializer.validated_data.get('name_ar', ''),
            is_default=serializer.validated_data.get('is_default', False),
        )
        return Response(
            SavedListSerializer(saved_list).data,
            status=status.HTTP_201_CREATED,
        )


class SavedListDetailView(APIView):
    """Get details of a specific saved list"""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, list_id):
        try:
            saved_list = get_list_by_id(list_id, request.user)
            return Response(SavedListSerializer(saved_list).data)
        except SavedList.DoesNotExist:
            return Response(
                {'error': 'Saved list not found'},
                status=status.HTTP_404_NOT_FOUND,
            )


class AddItemToListView(APIView):
    """Add an item to a saved list"""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, list_id):
        serializer = AddItemSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            item = add_item_to_list(
                user=request.user,
                list_id=list_id,
                product_id=serializer.validated_data['product_id'],
                quantity=serializer.validated_data.get('quantity', 1),
                notes=serializer.validated_data.get('notes', ''),
            )
            from ..serializers import SavedListItemSerializer
            return Response(
                SavedListItemSerializer(item).data,
                status=status.HTTP_201_CREATED,
            )
        except Exception as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST,
            )


class RemoveItemFromListView(APIView):
    """Remove an item from a saved list"""
    permission_classes = [permissions.IsAuthenticated]

    def delete(self, request, list_id, item_id):
        try:
            saved_list = remove_item_from_list(request.user, list_id, item_id)
            return Response(status=status.HTTP_204_NO_CONTENT)
        except Exception as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST,
            )


class ReorderListView(APIView):
    """Add all items from a saved list to the cart"""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, list_id):
        try:
            items_added = reorder_list(request.user, list_id)
            return Response({
                'status': 'success',
                'items_added_to_cart': items_added,
            })
        except Exception as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST,
            )


class FrequentItemsListView(generics.ListAPIView):
    """List frequently ordered items for the current user"""
    serializer_class = FrequentItemSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return get_frequent_items(self.request.user)


class SmartReorderSuggestionsView(generics.ListAPIView):
    """Get smart reorder suggestions"""
    serializer_class = FrequentItemSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return get_smart_reorder_suggestions(self.request.user)
