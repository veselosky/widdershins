from django.test import TransactionTestCase, override_settings
from django.urls import reverse


@override_settings(SITE_ID=1)
class HealthCheckTests(TransactionTestCase):
    def test_health_check_returns_200(self):
        response = self.client.get(reverse("health_check"))

        self.assertEqual(response.status_code, 200)
