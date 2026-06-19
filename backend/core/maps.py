"""
Maps service abstraction
"""
from abc import ABC, abstractmethod
from django.conf import settings
from typing import Tuple, Dict
import requests

class MapsService(ABC):
    """Abstract maps service interface"""
    
    @abstractmethod
    def geocode(self, address: str) -> Tuple[float, float]:
        """Convert address to coordinates (lat, lng)"""
        pass

    @abstractmethod
    def reverse_geocode(self, lat: float, lng: float) -> str:
        """Convert coordinates to address"""
        pass

    @abstractmethod
    def calculate_route(self, origin: Tuple[float, float], destination: Tuple[float, float]) -> Dict:
        """Calculate route with distance, duration, and polyline"""
        pass

class OpenMapsProvider(MapsService):
    """OpenStreetMap Nominatim provider"""
    
    def __init__(self):
        self.base_url = 'https://nominatim.openstreetmap.org'
        self.headers = {'User-Agent': 'ShoubraExpress/1.0'}

    def geocode(self, address: str) -> Tuple[float, float]:
        response = requests.get(
            f'{self.base_url}/search',
            params={'q': address, 'format': 'json', 'limit': 1},
            headers=self.headers,
            timeout=10
        )
        response.raise_for_status()
        data = response.json()
        if not data:
            raise ValueError(f"Address not found: {address}")
        return float(data[0]['lat']), float(data[0]['lon'])

    def reverse_geocode(self, lat: float, lng: float) -> str:
        response = requests.get(
            f'{self.base_url}/reverse',
            params={'lat': lat, 'lon': lng, 'format': 'json'},
            headers=self.headers,
            timeout=10
        )
        response.raise_for_status()
        data = response.json()
        return data.get('display_name', '')

    def calculate_route(self, origin: Tuple[float, float], destination: Tuple[float, float]) -> Dict:
        # Simplified distance calculation (Haversine formula)
        # In production, use OSRM or similar
        from math import radians, cos, sin, asin, sqrt
        
        lat1, lon1 = radians(origin[0]), radians(origin[1])
        lat2, lon2 = radians(destination[0]), radians(destination[1])
        
        dlon = lon2 - lon1
        dlat = lat2 - lat1
        a = sin(dlat/2)**2 + cos(lat1) * cos(lat2) * sin(dlon/2)**2
        c = 2 * asin(sqrt(a))
        r = 6371  # Radius of earth in kilometers
        
        distance_km = c * r
        duration_minutes = distance_km * 3  # Assume 20 km/h average speed
        
        return {
            'distance_km': round(distance_km, 2),
            'duration_minutes': round(duration_minutes, 0),
            'polyline': None  # Would need OSRM for actual polyline
        }

class GoogleMapsProvider(MapsService):
    """Google Maps provider"""
    
    def __init__(self, api_key: str):
        self.api_key = api_key
        self.base_url = 'https://maps.googleapis.com/maps/api'

    def geocode(self, address: str) -> Tuple[float, float]:
        response = requests.get(
            f'{self.base_url}/geocode/json',
            params={'address': address, 'key': self.api_key},
            timeout=10
        )
        response.raise_for_status()
        data = response.json()
        if data['status'] != 'OK' or not data['results']:
            raise ValueError(f"Address not found: {address}")
        location = data['results'][0]['geometry']['location']
        return location['lat'], location['lng']

    def reverse_geocode(self, lat: float, lng: float) -> str:
        response = requests.get(
            f'{self.base_url}/geocode/json',
            params={'latlng': f'{lat},{lng}', 'key': self.api_key},
            timeout=10
        )
        response.raise_for_status()
        data = response.json()
        if data['status'] != 'OK' or not data['results']:
            return ''
        return data['results'][0]['formatted_address']

    def calculate_route(self, origin: Tuple[float, float], destination: Tuple[float, float]) -> Dict:
        response = requests.get(
            f'{self.base_url}/directions/json',
            params={
                'origin': f'{origin[0]},{origin[1]}',
                'destination': f'{destination[0]},{destination[1]}',
                'key': self.api_key
            },
            timeout=10
        )
        response.raise_for_status()
        data = response.json()
        if data['status'] != 'OK' or not data['routes']:
            raise ValueError("Route not found")
        
        route = data['routes'][0]['legs'][0]
        return {
            'distance_km': route['distance']['value'] / 1000,
            'duration_minutes': route['duration']['value'] / 60,
            'polyline': data['routes'][0]['overview_polyline']['points']
        }

def get_maps_service() -> MapsService:
    """Factory function to get the configured maps service"""
    if settings.MAPS_PROVIDER == 'google':
        return GoogleMapsProvider(api_key=settings.GOOGLE_MAPS_API_KEY)
    else:
        return OpenMapsProvider()
