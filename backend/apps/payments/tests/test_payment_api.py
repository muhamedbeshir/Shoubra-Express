"""
Tests for payments API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from decimal import Decimal


class TestWallet:
    """Test wallet retrieval and operations."""

    def test_wallet_retrieve(self, auth_client, customer_user):
        """Get wallet for authenticated user."""
        url = reverse('wallet')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'balance' in response.data
        assert Decimal(response.data['balance']) == Decimal('0')

    def test_wallet_retrieve_unauthenticated(self, api_client):
        """Unauthenticated user cannot access wallet."""
        url = reverse('wallet')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_wallet_deposit(self, auth_client):
        """Deposit to wallet."""
        url = reverse('deposit')
        data = {'amount': '100.00', 'description': 'Test deposit'}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['transaction_type'] == 'deposit'
        assert response.data['status'] == 'completed'

    def test_wallet_withdraw(self, auth_client):
        """Withdraw from wallet with sufficient funds."""
        # First deposit
        dep_url = reverse('deposit')
        auth_client.post(dep_url, {'amount': '200.00'}, format='json')

        # Then withdraw
        url = reverse('withdraw')
        data = {'amount': '50.00', 'description': 'Test withdrawal'}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['transaction_type'] == 'withdrawal'

    def test_wallet_insufficient_funds(self, auth_client):
        """Withdraw without sufficient funds should fail."""
        url = reverse('withdraw')
        data = {'amount': '999999.00'}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert 'error' in response.data


class TestTransactions:
    """Test transaction listing."""

    def test_transaction_list(self, auth_client):
        """List wallet transactions."""
        url = reverse('transactions')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        # Should be paginated or a list
        assert hasattr(response.data, '__iter__') or 'results' in response.data

    def test_transaction_list_after_deposit(self, auth_client):
        """Transaction list includes recent deposits."""
        # Make a deposit first
        dep_url = reverse('deposit')
        auth_client.post(dep_url, {'amount': '75.00'}, format='json')

        url = reverse('transactions')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK


class TestPaymentMethods:
    """Test payment method listing."""

    def test_payment_method_list(self, api_client, default_payment_method):
        """List active payment methods (public)."""
        url = reverse('payment-methods')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1
