from django.db import models

# Create your models here.
class Event(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(unique=True, max_length=200)
    members = models.ManyToManyField("users.models.User", null=True, blank=True)
    sponsored_by = models.ManyToManyField("shop.models.Sponsor")
    latitude = models.DecimalField(null=True, blank=True)
    longitude = models.DecimalField(null=True, blank=True)
    start_date = models.DateField()
    time_period = models.DurationField()