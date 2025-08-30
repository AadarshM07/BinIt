from django.db import models
from users.models import CustomUser

# Create your models here.
class Reward(models.Model):
    id = models.AutoField(primary_key=True)
    cover = models.ImageField(upload_to='reward_covers/')
    name = models.CharField(max_length=255)
    description = models.TextField()
    price = models.IntegerField()
    sponsor = models.ManyToManyField(CustomUser)