from django.db import models

# Create your models here.
class Event(models.Model):
    id = models.AutoField(primary_key=True)
    title = models.CharField(unique=True, max_length=255)
    description = models.TextField()
    members = models.ManyToManyField("users.models.User", null=True, blank=True)
    sponsored_by = models.ManyToManyField("shop.models.Sponsor")
    latitude = models.DecimalField()
    longitude = models.DecimalField()
    accuracy = models.DecimalField()
    start_date = models.DateTimeField()
    end_date = models.DateTimeField()
    cover = models.ImageField(upload_to='event_cover/')