def calculate_total(price, quantity):
    if price < 0 or quantity < 0:
        raise ValueError("Price and quantity must be non-negative")
    return round(price * quantity, 2)


def apply_discount(total, discount):
    if total < 0 or not 0 <= discount <= 100:
        raise ValueError("Invalid total or discount")
    return round(total * (1 - discount / 100), 2)


def validate_order(order):
    return (
        isinstance(order, dict)
        and bool(order.get("item"))
        and isinstance(order.get("quantity"), int)
        and order["quantity"] > 0
    )


def process_order(order, payment_service):
    if not validate_order(order):
        raise ValueError("Invalid order")
    return payment_service.charge(order)
