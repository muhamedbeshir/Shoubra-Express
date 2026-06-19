"""
Orders API views
"""
from rest_framework import status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from ..serializers import (
    OrderSerializer, OrderListSerializer, OrderCreateSerializer,
    OrderStatusUpdateSerializer
)
from ..services import (
    create_order, confirm_order, assign_driver, update_order_status,
    cancel_order, get_orders_for_user, get_orders_for_store, get_order_detail
)
from apps.stores.selectors import get_store_by_id
from apps.addresses.services import get_address_by_id
from apps.payments.selectors import get_active_payment_methods
from apps.coupons.services import validate_and_apply_coupon
from ..models import Order


class OrderListView(generics.ListAPIView):
    """List user's orders"""
    serializer_class = OrderListSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        status_filter = self.request.query_params.get('status')
        return get_orders_for_user(self.request.user, status_filter)


class StoreOrderListView(generics.ListAPIView):
    """List orders for a store"""
    serializer_class = OrderListSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        store_id = self.kwargs.get('store_id')
        status_filter = self.request.query_params.get('status')
        try:
            store = get_store_by_id(store_id)
        except Exception:
            return Order.objects.none()
        return get_orders_for_store(store, status_filter)


class OrderDetailView(APIView):
    """Get order details"""
    permission_classes = [IsAuthenticated]

    def get(self, request, order_id):
        try:
            order = get_order_detail(order_id)
            # Verify access
            if order.user != request.user and not request.user.is_staff:
                return Response({'error': 'Order not found'}, status=status.HTTP_404_NOT_FOUND)
            return Response(OrderSerializer(order).data)
        except Exception:
            return Response({'error': 'Order not found'}, status=status.HTTP_404_NOT_FOUND)


class CreateOrderView(APIView):
    """Create a new order"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = OrderCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        try:
            store = get_store_by_id(serializer.validated_data['store_id'])
            delivery_address = get_address_by_id(serializer.validated_data['delivery_address_id'])

            # Verify address belongs to user
            if delivery_address.user != request.user:
                return Response(
                    {'error': 'Invalid delivery address'},
                    status=status.HTTP_400_BAD_REQUEST
                )

            payment_method_id = serializer.validated_data.get('payment_method_id')
            try:
                payment_method = get_active_payment_methods().get(id=payment_method_id)
            except Exception:
                return Response(
                    {'error': 'Invalid payment method'},
                    status=status.HTTP_400_BAD_REQUEST
                )

            # Handle coupon if provided
            coupon = None
            coupon_code = serializer.validated_data.get('coupon_code', '')
            if coupon_code:
                try:
                    coupon, discount = validate_and_apply_coupon(
                        coupon_code, request.user, 0, None
                    )
                except Exception:
                    pass

            order = create_order(
                user=request.user,
                store=store,
                items_data=serializer.validated_data['items'],
                delivery_address=delivery_address,
                payment_method=payment_method,
                delivery_fee=serializer.validated_data.get('delivery_fee', 0),
                notes=serializer.validated_data.get('notes', ''),
                coupon=coupon,
                scheduled_time=serializer.validated_data.get('scheduled_time'),
            )

            return Response(OrderSerializer(order).data, status=status.HTTP_201_CREATED)

        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)


class UpdateOrderStatusView(APIView):
    """Update order status (store/driver)"""
    permission_classes = [IsAuthenticated]

    def patch(self, request, order_id):
        serializer = OrderStatusUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        try:
            order = get_order_detail(order_id)
            new_status = serializer.validated_data['status']
            note = serializer.validated_data.get('note', '')

            if new_status == Order.Status.CANCELLED:
                order = cancel_order(order, changed_by=request.user, reason=note)
            else:
                order = update_order_status(
                    order, new_status,
                    changed_by=request.user, note=note
                )

            return Response(OrderSerializer(order).data)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)
