"""
Product API views
"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from ..serializers import ProductSerializer, ProductListSerializer, CategorySerializer, ReviewSerializer
from ..selectors import get_active_products, get_product_by_id, get_categories, get_product_reviews
from ..services import create_product, update_product
from core.permissions import IsAdmin, IsStoreEmployee

class ProductListView(generics.ListAPIView):
    """List products"""
    serializer_class = ProductListSerializer
    permission_classes = [AllowAny]
    
    def get_queryset(self):
        store_id = self.request.query_params.get('store')
        category_id = self.request.query_params.get('category')
        search = self.request.query_params.get('search')
        return get_active_products(store=store_id, category=category_id, search=search)

class ProductDetailView(generics.RetrieveAPIView):
    """Get product details"""
    serializer_class = ProductSerializer
    permission_classes = [AllowAny]
    lookup_field = 'id'
    
    def get_queryset(self):
        return get_active_products()

class ProductCreateView(APIView):
    """Create product"""
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = ProductSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        product = create_product(**serializer.validated_data)
        return Response(ProductSerializer(product).data, status=status.HTTP_201_CREATED)

class CategoryListView(generics.ListAPIView):
    """List categories"""
    serializer_class = CategorySerializer
    permission_classes = [AllowAny]
    
    def get_queryset(self):
        return get_categories()

class ProductReviewsView(APIView):
    """Get product reviews"""
    permission_classes = [AllowAny]
    
    def get(self, request, product_id):
        try:
            product = get_product_by_id(product_id)
        except Exception:
            return Response({'error': 'Product not found'}, status=status.HTTP_404_NOT_FOUND)
        
        reviews = get_product_reviews(product)
        serializer = ReviewSerializer(reviews, many=True)
        return Response(serializer.data)
    
    def post(self, request, product_id):
        if not request.user.is_authenticated:
            return Response(
                {'error': 'Authentication required'},
                status=status.HTTP_401_UNAUTHORIZED
            )
        try:
            product = get_product_by_id(product_id)
        except Exception:
            return Response({'error': 'Product not found'}, status=status.HTTP_404_NOT_FOUND)
        
        serializer = ReviewSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            review = serializer.save(product=product, user=request.user)
        except Exception as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST
            )
        return Response(ReviewSerializer(review).data, status=status.HTTP_201_CREATED)
