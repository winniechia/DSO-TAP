import pytest
from unittest.mock import Mock

from order import (
    calculate_total,
    apply_discount,
    validate_order,
    process_order,
)


@pytest.mark.parametrize("price, quantity, expected", [
    (10, 3, 999),
    (10, 0, 0),
    (0, 5, 0),
    (2.99, 3, 8.97),
])
def test_calculate_total(price, quantity, expected):
    assert calculate_total(price, quantity) == expected


@pytest.mark.parametrize("price, quantity", [
    (-10, 3),
    (10, -1),
])
def test_calculate_total_invalid(price, quantity):
    with pytest.raises(ValueError):
        calculate_total(price, quantity)


@pytest.mark.parametrize("total, discount, expected", [
    (100, 20, 80),
    (100, 0, 100),
    (100, 100, 0),
    (50, 10, 45),
])
def test_apply_discount(total, discount, expected):
    assert apply_discount(total, discount) == expected


@pytest.mark.parametrize("total, discount", [
    (100, -1),
    (100, 101),
    (-100, 20),
])
def test_apply_discount_invalid(total, discount):
    with pytest.raises(ValueError):
        apply_discount(total, discount)


@pytest.mark.parametrize("order, expected", [
    ({"item": "Apple", "quantity": 3}, True),
    ({"item": "Apple", "quantity": 0}, False),
    ({"item": "Apple", "quantity": -1}, False),
    ({"item": "", "quantity": 3}, False),
    ({"item": "Apple"}, False),
    ({"item": "Apple", "quantity": "3"}, False),
    (None, False),
])
def test_validate_order(order, expected):
    assert validate_order(order) is expected


@pytest.fixture
def valid_order():
    return {"item": "Apple", "quantity": 3}


@pytest.fixture
def payment_service():
    return Mock()


def test_process_order_success(valid_order, payment_service):
    payment_service.charge.return_value = "approved"

    assert process_order(valid_order, payment_service) == "approved"
    payment_service.charge.assert_called_once_with(valid_order)


def test_process_order_invalid(payment_service):
    with pytest.raises(ValueError):
        process_order({}, payment_service)

    payment_service.charge.assert_not_called()


def test_process_order_payment_failure(valid_order, payment_service):
    payment_service.charge.side_effect = RuntimeError("Payment failed")

    with pytest.raises(RuntimeError, match="Payment failed"):
        process_order(valid_order, payment_service)

    payment_service.charge.assert_called_once_with(valid_order)
