"""
Inventory API views
"""
from rest_framework import status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from ..serializers import (
    StockMovementSerializer, InventoryAlertSerializer, StockAdjustSerializer
)
from ..services import (
    get_stock_level, adjust_stock, get_movement_history,
    set_alert_threshold, get_product_stores
)
from ..selectors import get_store_alerts
from apps.products.selectors import get_product_by_id
from apps.stores.selectors import get_store_by_id


class StockLevelView(APIView):
    """Get stock level for a product in a store"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        product_id = request.query_params.get('product_id')
        store_id = request.query_params.get('store_id')

        if not product_id or not store_id:
            return Response(
                {'error': 'product_id and store_id are required'},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            product = get_product_by_id(product_id)
            store = get_store_by_id(store_id)
            level = get_stock_level(product, store)
            return Response({
                'product_id': product_id,
                'store_id': store_id,
                'current_stock': level
            })
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_404_NOT_FOUND)


class StockMovementListView(generics.ListAPIView):
    """List stock movements for a product in a store"""
    serializer_class = StockMovementSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        product_id = self.request.query_params.get('product_id')
        store_id = self.request.query_params.get('store_id')
        if product_id and store_id:
            try:
                product = get_product_by_id(product_id)
                store = get_store_by_id(store_id)
                return get_movement_history(product, store)
            except Exception:
                pass
        return StockMovement.objects.none()


class StockAdjustView(APIView):
    """Adjust stock level"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = StockAdjustSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        store_id = request.data.get('store_id')
        if not store_id:
            return Response(
                {'error': 'store_id is required'},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            product = get_product_by_id(serializer.validated_data['product_id'])
            store = get_store_by_id(store_id)

            movement = adjust_stock(
                product=product,
                store=store,
                quantity_change=serializer.validated_data['quantity_change'],
                movement_type=serializer.validated_data['movement_type'],
                reference=serializer.validated_data.get('reference', ''),
                note=serializer.validated_data.get('note', ''),
                created_by=request.user,
            )

            return Response(
                StockMovementSerializer(movement).data,
                status=status.HTTP_201_CREATED
            )
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)


class InventoryAlertListView(generics.ListAPIView):
    """List inventory alerts for a store"""
    serializer_class = InventoryAlertSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        store_id = self.request.query_params.get('store_id')
        if store_id:
            try:
                store = get_store_by_id(store_id)
                return get_store_alerts(store)
            except Exception:
                pass
        return InventoryAlert.objects.none()


class InventoryAlertCreateView(APIView):
    """Create or update inventory alert threshold"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        product_id = request.data.get('product_id')
        store_id = request.data.get('store_id')
        threshold = request.data.get('threshold')

        if not all([product_id, store_id, threshold]):
            return Response(
                {'error': 'product_id, store_id, and threshold are required'},
                status=status.HTTP_400_BAD_REQUEST
            )

        try:
            product = get_product_by_id(product_id)
            store = get_store_by_id(store_id)
            alert = set_alert_threshold(product, store, threshold)
            return Response(InventoryAlertSerializer(alert).data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)
