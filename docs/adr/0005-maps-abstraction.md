# Architecture Decision Record: Maps Provider Abstraction

## Status
Accepted

## Context
Shubra Express needs maps for geocoding, reverse-geocoding, and route optimization. We want to support both OpenMaps (free) and Google Maps (paid) with the ability to switch via dashboard settings.

## Decision
- `MapsService` interface with `OpenMapsProvider` and `GoogleMapsProvider` implementations
- Provider selected at runtime based on `PlatformSetting.maps_provider`
- All map operations go through the service, not directly to providers

## Rationale
1. **No Vendor Lock-in**: Can switch providers without code changes
2. **Cost Control**: Start with OpenMaps (free), upgrade to Google when needed
3. **Testable**: Can mock MapsService in tests
4. **Consistent API**: All map operations use the same interface

## Implementation
```python
# core/maps/base.py
from abc import ABC, abstractmethod

class MapsService(ABC):
    @abstractmethod
    def geocode(self, address: str) -> tuple[float, float]:
        """Convert address to coordinates (lat, lng)"""
        pass

    @abstractmethod
    def reverse_geocode(self, lat: float, lng: float) -> str:
        """Convert coordinates to address"""
        pass

    @abstractmethod
    def calculate_route(self, origin: tuple[float, float], destination: tuple[float, float]) -> dict:
        """Calculate route with distance, duration, and polyline"""
        pass

# core/maps/openmaps.py
class OpenMapsProvider(MapsService):
    def __init__(self, api_key: str = None):
        self.api_key = api_key  # Optional for rate-limited usage

    def geocode(self, address: str) -> tuple[float, float]:
        # Call OpenMaps API
        pass

# core/maps/google.py
class GoogleMapsProvider(MapsService):
    def __init__(self, api_key: str):
        self.api_key = api_key

    def geocode(self, address: str) -> tuple[float, float]:
        # Call Google Maps API
        pass

# apps/settings_app/services.py
def get_maps_service() -> MapsService:
    setting = get_platform_setting()
    if setting.maps_provider == 'google':
        return GoogleMapsProvider(api_key=settings.GOOGLE_MAPS_API_KEY)
    else:
        return OpenMapsProvider()
```

## Consequences
- **Positive**: Flexible, cost-effective, testable
- **Negative**: Slightly more complex than direct provider calls

## Alternatives Considered
- **Hardcode OpenMaps**: Simpler but no flexibility
- **Hardcode Google Maps**: Easier but expensive, vendor lock-in
- **Multiple providers simultaneously**: Overkill for current needs
