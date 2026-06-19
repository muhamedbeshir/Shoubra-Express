# Architecture Decision Record: Single Store / Multi Vendor Mode Toggle

## Status
Accepted

## Context
Shubra Express needs to support both single-store (owned warehouse) and multi-vendor (marketplace) modes. The admin should be able to switch between modes without code changes.

## Decision
- Store mode as a **platform setting** in the database
- `PlatformSetting.current_mode ∈ {single_store, multi_vendor}`
- `StoreModeMiddleware` injects mode into request context
- Service layer checks mode before executing mode-specific logic

## Rationale
1. **Flexibility**: Admin can switch modes based on business needs
2. **No Code Changes**: Mode switch is a DB update, not a deployment
3. **Testable**: Middleware can be mocked in tests
4. **Gradual Rollout**: Start single-store, expand to multi-vendor when ready

## Implementation
```python
# settings_app/models.py
class PlatformSetting(models.Model):
    MODE_CHOICES = [
        ('single_store', 'Single Store'),
        ('multi_vendor', 'Multi Vendor'),
    ]
    current_mode = models.CharField(max_length=20, choices=MODE_CHOICES, default='single_store')

# core/middleware.py
class StoreModeMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        from apps.settings_app.services import get_platform_setting
        request.store_mode = get_platform_setting().current_mode
        return self.get_response(request)

# apps/orders/services.py
def calculate_commission(order):
    if request.store_mode == 'multi_vendor':
        # Calculate commission
        return order.subtotal * 0.10
    else:
        # Single store: no commission
        return 0
```

## Consequences
- **Positive**: Flexible, no deployments for mode switch
- **Negative**: Requires middleware on every request (minimal overhead), mode-specific logic scattered in services

## Alternatives Considered
- **Environment variable**: Requires deployment for switch
- **Separate codebases**: More work, harder to maintain
- **Feature flags per feature**: Overkill for a single toggle
