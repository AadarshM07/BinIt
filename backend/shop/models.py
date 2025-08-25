from django.db import models
from users.models import Users

# Create your models here.
class Reward(models.Model):
    id = models.AutoField(primary_key=True)
    image = models.ImageField()
    name = models.CharField(max_length=255)
    description = models.TextField()
    credits = models.IntegerField()
    code = models.CharField(max_length=255)
    sponsor = models.ManyToManyField(Users)