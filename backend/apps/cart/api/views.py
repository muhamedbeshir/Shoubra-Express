"""
Cart API views
"""
from rest_framework import status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from ..serializers import CartSerializer, AddToCartSerializer, UpdateCartItemSerializer
from ..services import (
    get_or_create_cart, add_to_cart, update_cart_item_quantity,
    remove_from_cart, clear_cart
)
from apps.products.selectors import get_product_by_id
from apps.stores.selectors import get_store_by_id


class CartView(APIView):
    """Get current user's cart"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        store_id = request.query_params.get('store')
        if not store_id:
            return Response({'error': 'Store ID is required'}, status=status.HTTP_400_BAD_REQUEST)
        try:
            store = get_store_by_id(store_id)
        except Exception:
            return Response({'error': 'Store not found'}, status=status.HTTP_404_NOT_FOUND)
        cart = get_or_create_cart(request.user, store)
        return Response(CartSerializer(cart).data)


class AddToCartView(APIView):
    """Add item to cart"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = AddToCartSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        store_id = request.data.get('store_id')
        if not store_id:
            return Response({'error': 'Store ID is required'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            store = get_store_by_id(store_id)
            product = get_product_by_id(serializer.validated_data['product_id'])
        except Exception:
            return Response({'error': 'Product not found'}, status=status.HTTP_404_NOT_FOUND)

        cart = get_or_create_cart(request.user, store)
        try:
            cart_item = add_to_cart(cart, product, serializer.validated_data['quantity'])
            return Response(CartSerializer(cart).data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)


class UpdateCartItemView(APIView):
    """Update cart item quantity"""
    permission_classes = [IsAuthenticated]

    def patch(self, request, item_id):
        serializer = UpdateCartItemSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        store_id = request.data.get('store_id')
        if not store_id:
            return Response({'error': 'Store ID is required'}, status=status.HTTP_400_BAD_REQUEST)
        try:
            store = get_store_by_id(store_id)
        except Exception:
            return Response({'error': 'Store not found'}, status=status.HTTP_404_NOT_FOUND)
        cart = get_or_create_cart(request.user, store)
        try:
            cart_item = cart.items.get(id=item_id, is_deleted=False)
        except Exception:
            return Response({'error': 'Cart item not found'}, status=status.HTTP_404_NOT_FOUND)

        update_cart_item_quantity(cart_item, serializer.validated_data['quantity'])
        return Response(CartSerializer(cart).data)


class RemoveFromCartView(APIView):
    """Remove item from cart"""
    permission_classes = [IsAuthenticated]

    def delete(self, request, item_id):
        store_id = request.query_params.get('store')
        if not store_id:
            return Response({'error': 'Store ID is required'}, status=status.HTTP_400_BAD_REQUEST)
        try:
            store = get_store_by_id(store_id)
        except Exception:
            return Response({'error': 'Store not found'}, status=status.HTTP_404_NOT_FOUND)
        cart = get_or_create_cart(request.user, store)
        try:
            cart_item = cart.items.get(id=item_id, is_deleted=False)
            remove_from_cart(cart_item)
            return Response({'message': 'Item removed from cart'}, status=status.HTTP_200_OK)
        except Exception:
            return Response({'error': 'Cart item not found'}, status=status.HTTP_404_NOT_FOUND)


class ClearCartView(APIView):
    """Clear all items from cart"""
    permission_classes = [IsAuthenticated]

    def delete(self, request):
        store_id = request.query_params.get('store')
        if not store_id:
            return Response({'error': 'Store ID is required'}, status=status.HTTP_400_BAD_REQUEST)
        try:
            store = get_store_by_id(store_id)
            cart = get_or_create_cart(request.user, store)
            clear_cart(cart)
            return Response({'message': 'Cart cleared'}, status=status.HTTP_200_OK)
        except Exception:
            return Response({'error': 'Cart not found'}, status=status.HTTP_404_NOT_FOUND)
