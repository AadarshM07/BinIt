from django.contrib.auth.models import AbstractUser
from django.db import models

class CustomUser(AbstractUser):
    phone_number = models.CharField(max_length=15, blank=True, null=True)
    is_sponsor = models.BooleanField(default=False)
    credits = models.IntegerField(default=0)  # volunteer-specific
    #sponsor specific?
    #company_name = 
    
    def __str__(self):
        user_type = "Sponsor" if self.is_sponsor else "Volunteer"
        return f"{self.username} ({user_type})"
