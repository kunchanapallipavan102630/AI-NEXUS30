from django.conf import settings
from django.db import models

class TimeStamped(models.Model):
    created_at=models.DateTimeField(auto_now_add=True); updated_at=models.DateTimeField(auto_now=True)
    class Meta: abstract=True
class Profile(TimeStamped):
    user=models.OneToOneField(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='factory_profile')
    department=models.CharField(max_length=120,blank=True); location=models.CharField(max_length=120,blank=True)
class Machine(TimeStamped):
    STATUS=[('Online','Online'),('Offline','Offline'),('Warning','Warning')]
    owner=models.ForeignKey(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='machines')
    name=models.CharField(max_length=120); status=models.CharField(max_length=10,choices=STATUS,default='Offline')
    temperature=models.DecimalField(max_digits=6,decimal_places=2); power=models.DecimalField(max_digits=8,decimal_places=2)
    vibration=models.CharField(max_length=40); prediction=models.CharField(max_length=40); confidence=models.PositiveSmallIntegerField()
class Notification(TimeStamped):
    user=models.ForeignKey(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='notifications')
    title=models.CharField(max_length=160); message=models.TextField(); severity=models.CharField(max_length=20,default='info'); is_read=models.BooleanField(default=False)
class Report(TimeStamped):
    user=models.ForeignKey(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='reports')
    name=models.CharField(max_length=160); report_type=models.CharField(max_length=80); status=models.CharField(max_length=30,default='ready'); download_url=models.URLField(blank=True)
class WarehouseItem(TimeStamped):
    owner=models.ForeignKey(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='warehouse_items')
    sku=models.CharField(max_length=80); name=models.CharField(max_length=160); quantity=models.PositiveIntegerField(); reorder_level=models.PositiveIntegerField()
class EnergyReading(TimeStamped):
    owner=models.ForeignKey(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='energy_readings')
    consumed_kwh=models.DecimalField(max_digits=10,decimal_places=2); saved_kwh=models.DecimalField(max_digits=10,decimal_places=2); efficiency=models.DecimalField(max_digits=5,decimal_places=2)
class Prediction(TimeStamped):
    machine=models.ForeignKey(Machine,on_delete=models.CASCADE,related_name='predictions'); prediction=models.CharField(max_length=40); confidence=models.PositiveSmallIntegerField(); recommended_action=models.TextField(blank=True)
class UserSettings(TimeStamped):
    user=models.OneToOneField(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name='settings')
    email_alerts=models.BooleanField(default=True); theme=models.CharField(max_length=20,default='system'); refresh_interval=models.PositiveIntegerField(default=60)
