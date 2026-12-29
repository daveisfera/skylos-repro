import os

import django
from django.db import connection

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "settings")
django.setup()

from shop.models import Order

with connection.schema_editor() as editor:
    editor.create_model(Order)
Order.objects.create(pk=1, total=5)
print(Order.objects.get(pk=1).receipt())
