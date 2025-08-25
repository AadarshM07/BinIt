from django.db import models


class WasteRecord(models.Model):
    image_blob = models.BinaryField()                 
    description = models.TextField(blank=True, null=True)
    metrics = models.JSONField()
    latitude = models.TextField(null=False, blank=False)
    longitude = models.TextField(null=False, blank=False)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Record {self.id} - {self.description or 'No description'}"
