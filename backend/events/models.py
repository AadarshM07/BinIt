from django.db import models

# Create your models here.
class Event(models.Model):
    id = models.AutoField(primary_key=True)
    title = models.CharField(unique=True, max_length=255)
    description = models.TextField()
    members = models.ManyToManyField("users.CustomUser", related_name="participated_events", blank=True)
    sponsored_by = models.ManyToManyField("users.CustomUser", related_name="sponsored_events")
    latitude = models.DecimalField(decimal_places=6, max_digits=15) # decimal places might need changing
    longitude = models.DecimalField(decimal_places=6, max_digits=15)
    accuracy = models.DecimalField(decimal_places=6, max_digits=15)
    start_date = models.DateTimeField()
    end_date = models.DateTimeField()
    cover = models.ImageField(upload_to='event_cover/')