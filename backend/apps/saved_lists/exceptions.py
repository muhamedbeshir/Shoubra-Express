"""
Saved Lists exceptions
"""
from core.exceptions import ServiceValidationError


class SavedListError(ServiceValidationError):
    """Base saved list exception"""
    def __init__(self, message="Saved list error"):
        super().__init__(message, code='saved_list_error')


class ListNotFoundError(SavedListError):
    """Raised when saved list is not found"""
    def __init__(self, message="Saved list not found"):
        super().__init__(message)
        self.code = 'list_not_found'


class ItemAlreadyInListError(SavedListError):
    """Raised when item already exists in the list"""
    def __init__(self, message="Item already in this list"):
        super().__init__(message)
        self.code = 'item_already_in_list'
