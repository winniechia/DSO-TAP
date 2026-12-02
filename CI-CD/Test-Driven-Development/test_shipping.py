import pytest
from shipping import calculate_shipping


def test_standard_shipping():
    assert calculate_shipping(20) == 5


def test_free_shipping():
    assert calculate_shipping(50) == 0


def test_negative_order_amount():
    with pytest.raises(ValueError):
        calculate_shipping(-1)


@pytest.mark.parametrize("amount, expected", [
    (0, 5),
    (49.99, 5),
    (50, 0),
    (100, 0),
])
def test_shipping_boundaries(amount, expected):
    assert calculate_shipping(amount) == expected
