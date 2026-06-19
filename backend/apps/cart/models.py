"""
Cart models
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class Cart(BaseModel):
    """Shopping cart for user"""
    user = models.OneToOneField(
        'accounts.User', on_delete=models.CASCADE,
        related_name='cart', verbose_name=_('user')
    )
    store = models.ForeignKey(
        'stores.Store', on_delete=models.CASCADE,
        related_name='carts', verbose_name=_('store')
    )

    class Meta:
        verbose_name = _('cart')
        verbose_name_plural = _('carts')

    def __str__(self):
        return f"Cart: {self.user.email} - {self.store.name}"

    @property
    def total_items(self):
        return self.items.filter(is_deleted=False).count()

    @property
    def total_price(self):
        return sum(item.subtotal for item in self.items.filter(is_deleted=False))


class CartItem(BaseModel):
    """Item in a shopping cart"""
    cart = models.ForeignKey(
        Cart, on_delete=models.CASCADE,
        related_name='items', verbose_name=_('cart')
    )
    product = models.ForeignKey(
        'products.Product', on_delete=models.CASCADE,
        related_name='cart_items', verbose_name=_('product')
    )
    quantity = models.PositiveIntegerField(_('quantity'), default=1)
    unit_price = models.DecimalField(_('unit price'), max_digits=10, decimal_places=2)
    subtotal = models.DecimalField(_('subtotal'), max_digits=10, decimal_places=2)

    class Meta:
        verbose_name = _('cart item')
        verbose_name_plural = _('cart items')
        unique_together = [['cart', 'product']]

    def __str__(self):
        return f"{self.product.name} x {self.quantity}"

    def save(self, *args, **kwargs):
        self.subtotal = self.unit_price * self.quantity
        super().save(*args, **kwargs)
