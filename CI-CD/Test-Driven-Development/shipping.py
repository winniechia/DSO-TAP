STANDARD_SHIPPING_FEE = 5
FREE_SHIPPING_THRESHOLD = 50


def calculate_shipping(order_amount):
    """Calculate shipping fees for a valid order amount."""
    if order_amount < 0:
        raise ValueError("Order amount cannot be negative")

    if order_amount >= FREE_SHIPPING_THRESHOLD:
        return 0

    return STANDARD_SHIPPING_FEE
