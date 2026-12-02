def calculate_shipping(order_amount):
    if order_amount < 0:
        raise ValueError("Order amount cannot be negative")
    if order_amount >= 50:
        return 0
    return 5
