from shipping import calculate_shipping


def test_standard_shipping():
    assert calculate_shipping(20) == 5
