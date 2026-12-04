import pytest

from cicore.models import Event


@pytest.fixture
def test_event(db):
    event = Event.objects.create(name="test")
    event.rounds.create(name="round one", slug="one", number=1)
    event.rounds.create(name="round two", slug="two", number=2)
    return event
